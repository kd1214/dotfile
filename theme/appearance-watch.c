/* Zero-polling macOS appearance watcher (~1.5 MB RSS, 0.0% idle CPU).
 *
 * Watches macOS dark/light transitions via TWO independent kernel/OS channels:
 *   1. CoreFoundation Distributed Notifications:
 *        - ApplePrivateInterfaceThemeChangedNotification (System Settings & Auto)
 *        - AppleInterfaceThemeChangedNotification (AppleScript / legacy)
 *        - com.apple.screenIsUnlocked (wake/unlock after missed transitions)
 *   2. Kernel kqueue/vnode watch (DISPATCH_SOURCE_TYPE_VNODE) on
 *      ~/Library/Preferences/.GlobalPreferences.plist — guaranteed backstop
 *      whenever cfprefsd commits an AppleInterfaceStyle update to disk, even
 *      if distnoted skips or throttles a notification.
 *
 * Always delegates detection/apply to a fresh ~/.local/bin/theme-switch sync
 * child process so no preference state is ever cached in-process.
 */
#include <CoreFoundation/CoreFoundation.h>
#include <dispatch/dispatch.h>
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <signal.h>
#include <spawn.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;

static char g_switch_bin[PATH_MAX];
static char g_plist_path[PATH_MAX];
static uint64_t g_event_gen = 0;
static dispatch_source_t g_vnode_src = NULL;
static dispatch_queue_t g_sync_queue = NULL;

static void run_sync_blocking(void) {
  char *argv[] = { g_switch_bin, "sync", NULL };
  posix_spawnattr_t attr;
  if (posix_spawnattr_init(&attr) != 0) {
    return;
  }

  sigset_t sigdef;
  sigemptyset(&sigdef);
  sigaddset(&sigdef, SIGTERM);
  sigaddset(&sigdef, SIGINT);
  posix_spawnattr_setsigdefault(&attr, &sigdef);
  posix_spawnattr_setflags(&attr, POSIX_SPAWN_SETSIGDEF | POSIX_SPAWN_CLOEXEC_DEFAULT);

  pid_t pid = 0;
  int rc = posix_spawn(&pid, g_switch_bin, NULL, &attr, argv, environ);
  posix_spawnattr_destroy(&attr);

  if (rc == 0 && pid > 0) {
    int status = 0;
    while (waitpid(pid, &status, 0) < 0 && errno == EINTR) {}
  }
}

static void run_sync(void) {
  dispatch_async(g_sync_queue, ^{
    run_sync_blocking();
  });
}

static void schedule_sync(void) {
  uint64_t gen = ++g_event_gen;
  /* First sync after 150ms; follow-up at 1000ms absorbs any cfprefsd lag. */
  dispatch_after(
      dispatch_time(DISPATCH_TIME_NOW, 150 * NSEC_PER_MSEC),
      dispatch_get_main_queue(),
      ^{
        if (gen == g_event_gen) {
          run_sync();
        }
      });
  dispatch_after(
      dispatch_time(DISPATCH_TIME_NOW, 1000 * NSEC_PER_MSEC),
      dispatch_get_main_queue(),
      ^{
        if (gen == g_event_gen) {
          run_sync();
        }
      });
}

static void watch_global_plist(void);

static void schedule_rewatch(void) {
  dispatch_after(
      dispatch_time(DISPATCH_TIME_NOW, 200 * NSEC_PER_MSEC),
      dispatch_get_main_queue(),
      ^{
        watch_global_plist();
      });
}

static void watch_global_plist(void) {
  if (g_vnode_src) {
    dispatch_source_t old = g_vnode_src;
    g_vnode_src = NULL;
    dispatch_source_cancel(old);
    dispatch_release(old);
  }

  int fd = open(g_plist_path, O_EVTONLY | O_CLOEXEC);
  if (fd < 0) {
    schedule_rewatch();
    return;
  }

  dispatch_source_t src = dispatch_source_create(
      DISPATCH_SOURCE_TYPE_VNODE,
      (uintptr_t)fd,
      DISPATCH_VNODE_DELETE | DISPATCH_VNODE_WRITE | DISPATCH_VNODE_RENAME | DISPATCH_VNODE_REVOKE,
      dispatch_get_main_queue());
  if (!src) {
    close(fd);
    schedule_rewatch();
    return;
  }

  g_vnode_src = src;
  dispatch_source_set_event_handler(src, ^{
    unsigned long flags = dispatch_source_get_data(src);
    schedule_sync();
    if (flags & (DISPATCH_VNODE_DELETE | DISPATCH_VNODE_RENAME | DISPATCH_VNODE_REVOKE)) {
      /* cfprefsd atomically replaces the plist via rename(); re-attach to the new inode. */
      watch_global_plist();
    }
  });
  dispatch_source_set_cancel_handler(src, ^{
    close(fd);
  });
  dispatch_resume(src);
}

static void on_notification(
    CFNotificationCenterRef center,
    void *observer,
    CFNotificationName name,
    const void *object,
    CFDictionaryRef user_info) {
  (void)center;
  (void)observer;
  (void)name;
  (void)object;
  (void)user_info;
  schedule_sync();
}

static dispatch_source_t watch_signal(int sig) {
  signal(sig, SIG_IGN);
  dispatch_source_t src = dispatch_source_create(
      DISPATCH_SOURCE_TYPE_SIGNAL, (uintptr_t)sig, 0, dispatch_get_main_queue());
  dispatch_source_set_event_handler(src, ^{
    CFRunLoopStop(CFRunLoopGetMain());
  });
  dispatch_resume(src);
  return src;
}

int main(void) {
  const char *home = getenv("HOME");
  if (!home || home[0] == '\0') {
    fprintf(stderr, "appearance-watch: HOME is not set\n");
    return 1;
  }
  int n = snprintf(g_switch_bin, sizeof(g_switch_bin), "%s/.local/bin/theme-switch", home);
  if (n <= 0 || (size_t)n >= sizeof(g_switch_bin)) {
    fprintf(stderr, "appearance-watch: switch path too long\n");
    return 1;
  }
  n = snprintf(
      g_plist_path,
      sizeof(g_plist_path),
      "%s/Library/Preferences/.GlobalPreferences.plist",
      home);
  if (n <= 0 || (size_t)n >= sizeof(g_plist_path)) {
    fprintf(stderr, "appearance-watch: plist path too long\n");
    return 1;
  }

  g_sync_queue = dispatch_queue_create("com.dotfile.appearance-watch.sync", DISPATCH_QUEUE_SERIAL);
  if (!g_sync_queue) {
    fprintf(stderr, "appearance-watch: failed to create sync queue\n");
    return 1;
  }

  dispatch_source_t sigterm_src = watch_signal(SIGTERM);
  dispatch_source_t sigint_src = watch_signal(SIGINT);

  /* Align state once at startup. */
  run_sync();

  /* Channel 1: kernel vnode watch on .GlobalPreferences.plist. */
  watch_global_plist();

  /* Channel 2: distributed notifications (instant when delivered). */
  CFNotificationCenterRef center = CFNotificationCenterGetDistributedCenter();
  CFNotificationCenterAddObserver(
      center,
      NULL,
      on_notification,
      CFSTR("ApplePrivateInterfaceThemeChangedNotification"),
      NULL,
      CFNotificationSuspensionBehaviorDeliverImmediately);
  CFNotificationCenterAddObserver(
      center,
      NULL,
      on_notification,
      CFSTR("AppleInterfaceThemeChangedNotification"),
      NULL,
      CFNotificationSuspensionBehaviorDeliverImmediately);
  CFNotificationCenterAddObserver(
      center,
      NULL,
      on_notification,
      CFSTR("com.apple.screenIsUnlocked"),
      NULL,
      CFNotificationSuspensionBehaviorDeliverImmediately);

  CFRunLoopRun();

  if (g_vnode_src) {
    dispatch_source_t old = g_vnode_src;
    g_vnode_src = NULL;
    dispatch_source_cancel(old);
    dispatch_release(old);
  }
  dispatch_source_cancel(sigterm_src);
  dispatch_release(sigterm_src);
  dispatch_source_cancel(sigint_src);
  dispatch_release(sigint_src);
  dispatch_release(g_sync_queue);
  return 0;
}

/* Zero-polling macOS appearance watcher (~1.5 MB RSS, 0.0% idle CPU).
 * Sleeps on CoreFoundation's distributed notification run loop and invokes
 * ~/.local/bin/theme-switch sync whenever AppleInterfaceThemeChangedNotification
 * or com.apple.screenIsUnlocked fires.
 *
 * Always delegates appearance detection to the fresh theme-switch child process
 * (never caches CFPreferences in-process) and runs a short follow-up sync to
 * absorb any cfprefsd flush lag during macOS Auto sunrise/sunset transitions.
 */
#include <CoreFoundation/CoreFoundation.h>
#include <dispatch/dispatch.h>
#include <errno.h>
#include <limits.h>
#include <signal.h>
#include <spawn.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;

static char switch_bin[PATH_MAX];
static uint64_t event_gen = 0;

static void run_sync(void) {
  char *argv[] = { switch_bin, "sync", NULL };
  pid_t pid = 0;
  if (posix_spawn(&pid, switch_bin, NULL, NULL, argv, environ) == 0 && pid > 0) {
    int status = 0;
    while (waitpid(pid, &status, 0) < 0 && errno == EINTR) {}
  }
}

static void schedule_sync(void) {
  uint64_t gen = ++event_gen;
  /* First sync after 150ms (lets cfprefsd commit the new AppleInterfaceStyle). */
  dispatch_after(
      dispatch_time(DISPATCH_TIME_NOW, 150 * NSEC_PER_MSEC),
      dispatch_get_main_queue(),
      ^{
        if (gen == event_gen) {
          run_sync();
        }
      });
  /* Follow-up sync at 800ms (idempotent no-op if already aligned; catches slow flushes). */
  dispatch_after(
      dispatch_time(DISPATCH_TIME_NOW, 800 * NSEC_PER_MSEC),
      dispatch_get_main_queue(),
      ^{
        if (gen == event_gen) {
          run_sync();
        }
      });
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
  int n = snprintf(switch_bin, sizeof(switch_bin), "%s/.local/bin/theme-switch", home);
  if (n <= 0 || (size_t)n >= sizeof(switch_bin)) {
    fprintf(stderr, "appearance-watch: path too long\n");
    return 1;
  }

  dispatch_source_t sigterm_src = watch_signal(SIGTERM);
  dispatch_source_t sigint_src = watch_signal(SIGINT);

  /* Align state once at startup. */
  run_sync();

  CFNotificationCenterRef center = CFNotificationCenterGetDistributedCenter();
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

  dispatch_source_cancel(sigterm_src);
  dispatch_source_cancel(sigint_src);
  return 0;
}

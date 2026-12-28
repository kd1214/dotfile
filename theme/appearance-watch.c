/* Zero-polling macOS appearance watcher (~1.5 MB RSS, 0.0% idle CPU).
 * Sleeps on CoreFoundation's distributed notification run loop and invokes
 * ~/.local/bin/theme-switch sync whenever AppleInterfaceThemeChangedNotification fires.
 */
#include <CoreFoundation/CoreFoundation.h>
#include <errno.h>
#include <limits.h>
#include <signal.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;

static char switch_bin[PATH_MAX];
static CFRunLoopRef main_loop = NULL;

static void run_sync(void) {
  char *argv[] = { switch_bin, "sync", NULL };
  pid_t pid = 0;
  if (posix_spawn(&pid, switch_bin, NULL, NULL, argv, environ) == 0 && pid > 0) {
    int status = 0;
    while (waitpid(pid, &status, 0) < 0 && errno == EINTR) {}
  }
}

static void on_theme_change(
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
  run_sync();
}

static void on_signal(int sig) {
  (void)sig;
  if (main_loop) {
    CFRunLoopStop(main_loop);
  }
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

  signal(SIGTERM, on_signal);
  signal(SIGINT, on_signal);

  /* Align state once at startup. */
  run_sync();

  main_loop = CFRunLoopGetCurrent();
  CFNotificationCenterRef center = CFNotificationCenterGetDistributedCenter();
  CFStringRef notif = CFSTR("AppleInterfaceThemeChangedNotification");
  CFNotificationCenterAddObserver(
      center,
      NULL,
      on_theme_change,
      notif,
      NULL,
      CFNotificationSuspensionBehaviorDeliverImmediately);

  CFRunLoopRun();
  return 0;
}

/* Zero-polling macOS appearance watcher (~1.5 MB RSS, 0.0% idle CPU).
 * Sleeps on CoreFoundation's distributed notification run loop and invokes
 * ~/.local/bin/theme-switch sync whenever AppleInterfaceThemeChangedNotification fires.
 */
#include <CoreFoundation/CoreFoundation.h>
#include <dispatch/dispatch.h>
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

static const char *detect_system_variant(void) {
  CFPreferencesAppSynchronize(kCFPreferencesAnyApplication);
  CFPropertyListRef style = CFPreferencesCopyAppValue(
      CFSTR("AppleInterfaceStyle"), kCFPreferencesAnyApplication);
  const char *variant = "light";
  if (style) {
    if (CFGetTypeID(style) == CFStringGetTypeID() &&
        CFStringCompare((CFStringRef)style, CFSTR("Dark"), 0) == kCFCompareEqualTo) {
      variant = "dark";
    }
    CFRelease(style);
  }
  return variant;
}

static void run_sync(void) {
  const char *variant = detect_system_variant();
  char *argv[] = { switch_bin, "sync", (char *)variant, NULL };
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
  CFStringRef notif = CFSTR("AppleInterfaceThemeChangedNotification");
  CFNotificationCenterAddObserver(
      center,
      NULL,
      on_theme_change,
      notif,
      NULL,
      CFNotificationSuspensionBehaviorDeliverImmediately);

  CFRunLoopRun();

  dispatch_source_cancel(sigterm_src);
  dispatch_source_cancel(sigint_src);
  return 0;
}

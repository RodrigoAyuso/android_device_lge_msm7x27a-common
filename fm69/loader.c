#define LOG_TAG "FM69"
#include <cutils/log.h>
#include <cutils/properties.h>
#include <errno.h>
#include <signal.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

static int prop_equals(const char *key, const char *expected)
{
    char v[PROPERTY_VALUE_MAX];
    property_get(key, v, "");
    return strcmp(v, expected) == 0;
}

int main(void)
{
    const char path[] = "/system/bin/fm_qsoc_patches_vee3";
    pid_t pid, done;
    int status = 0;
    struct timespec start, now;
    struct stat st;
    const char *paths[] = {"/data/app/fm_cal", "/data/app/fm_dld_enable"};
    unsigned int i;

    if (!prop_equals("ro.product.device", "vee3") ||
        !prop_equals("ro.board.platform", "msm7x27a") ||
        !prop_equals("hw.fm.version", "67240453") ||
        !prop_equals("hw.fm.mode", "normal") ||
        !prop_equals("hw.fm.init", "0")) {
        ALOGE("Refusing loader: unexpected device, chip or state");
        return 1;
    }

    /* Do not follow links or modify non-regular calibration files. */
    for (i = 0; i < sizeof(paths) / sizeof(paths[0]); i++) {
        if (lstat(paths[i], &st) == 0) {
            if (!S_ISREG(st.st_mode) || st.st_uid != 0 || st.st_nlink != 1) {
                ALOGE("Unsafe existing path: %s", paths[i]);
                return 1;
            }
        } else if (errno != ENOENT) {
            ALOGE("Cannot inspect %s: %s", paths[i], strerror(errno));
            return 1;
        }
    }

    if (clock_gettime(CLOCK_MONOTONIC, &start) < 0)
        return 1;
    ALOGI("Starting WCN2243 2.0 patch download");
    pid = fork();
    if (pid < 0)
        return 1;
    if (pid == 0) {
        execl(path, path, "67240453", "0", "false", (char *)0);
        _exit(127);
    }

    /* Stock JNI waits up to 9 seconds. Stop the writer before that expires. */
    for (;;) {
        done = waitpid(pid, &status, WNOHANG);
        if (done == pid)
            break;
        if (done < 0 && errno != EINTR) {
            kill(pid, SIGKILL);
            while (waitpid(pid, &status, 0) < 0 && errno == EINTR) {}
            return 1;
        }
        if (clock_gettime(CLOCK_MONOTONIC, &now) < 0 ||
            (now.tv_sec - start.tv_sec) * 1000L +
            (now.tv_nsec - start.tv_nsec) / 1000000L >= 7000) {
            kill(pid, SIGKILL);
            while (waitpid(pid, &status, 0) < 0 && errno == EINTR) {}
            ALOGE("Patch download exceeded 7s; restart the phone before retrying");
            return 1;
        }
        usleep(20000);
    }
    if (!WIFEXITED(status) || WEXITSTATUS(status) != 0) {
        ALOGE("Patch downloader failed, wait status=%d", status);
        return 1;
    }

    /* Never fake readiness. A successful legacy return is required. */
    if (property_set("hw.fm.init", "1") != 0) {
        ALOGE("Unable to publish hw.fm.init");
        return 1;
    }
    ALOGI("Patch download completed; hw.fm.init=1");
    return 0;
}

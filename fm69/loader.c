#define LOG_TAG "FM69"
#include <cutils/log.h>
#include <cutils/properties.h>
#include <errno.h>
#include <fcntl.h>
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

/* The downloader exits with 0 even if a DAC register write fails. Its log is
 * the only result. "UnConfiguring DAC" (digital) must not match. */
static int dac_configured(const char *path)
{
    char buf[1024];
    ssize_t n;
    int fd = open(path, O_RDONLY | O_NOFOLLOW | O_CLOEXEC);

    if (fd < 0)
        return 0;
    n = read(fd, buf, sizeof(buf) - 1);
    close(fd);
    if (n <= 0)
        return 0;
    buf[n] = '\0';
    return strstr(buf, "\nConfiguring DAC : Success") != NULL;
}

int main(void)
{
    const char path[] = "/system/bin/fm_qsoc_patches_vee3";
    pid_t pid, done;
    int status = 0;
    struct timespec start, now;
    struct stat st;
    char version[PROPERTY_VALUE_MAX];
    const char dac_log[] = "/data/app/fm_dacconfig_mode";
    const char *paths[] = {"/data/app/fm_cal", "/data/app/fm_dld_enable", dac_log};
    unsigned int i;
    /* "normal": firmware, before RX. "config_dac": analog DAC, after RX is on. */
    const int dac = prop_equals("hw.fm.mode", "config_dac");
    const long limit_ms = dac ? 3000L : 7000L;

    if ((!prop_equals("ro.product.device", "vee3") &&
         !prop_equals("ro.product.device", "v1")) ||
        !prop_equals("ro.board.platform", "msm7x27a") ||
        (!dac && !prop_equals("hw.fm.mode", "normal")) ||
        !prop_equals("hw.fm.init", "0")) {
        ALOGE("Refusing loader: unexpected device or state");
        return 1;
    }

    /* The downloader knows WCN2243 2.0 (Vee3) and 2.1 (V1). Any other revision works
     * with the firmware it has in ROM, as it did before there was a loader. */
    property_get("hw.fm.version", version, "unknown");
    if (strcmp(version, "67240453") != 0 && strcmp(version, "67240713") != 0) {
        if (dac) {
            ALOGE("No DAC configuration for chip %s", version);
            return 1;
        }
        ALOGW("No patches for chip %s; using its own firmware", version);
        return property_set("hw.fm.init", "1") != 0;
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

    /* The downloader silently skips the DAC without this property. */
    if (dac && !prop_equals("ro.fm.analogpath.supported", "true")) {
        ALOGE("ro.fm.analogpath.supported is not true; DAC not configured");
        return 1;
    }
    if (dac && unlink(dac_log) < 0 && errno != ENOENT) {
        ALOGE("Cannot clear %s: %s", dac_log, strerror(errno));
        return 1;
    }

    if (clock_gettime(CLOCK_MONOTONIC, &start) < 0)
        return 1;
    ALOGI("%s for WCN2243 %s", dac ? "Configuring the analog DAC" : "Starting the patch download",
          version);
    pid = fork();
    if (pid < 0)
        return 1;
    if (pid == 0) {
        if (dac)
            execl(path, path, version, "3", "true", (char *)0);
        else
            execl(path, path, version, "0", "false", (char *)0);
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
            (now.tv_nsec - start.tv_nsec) / 1000000L >= limit_ms) {
            kill(pid, SIGKILL);
            while (waitpid(pid, &status, 0) < 0 && errno == EINTR) {}
            ALOGE("Downloader exceeded %ld ms; restart the phone before retrying", limit_ms);
            return 1;
        }
        usleep(20000);
    }
    if (!WIFEXITED(status) || WEXITSTATUS(status) != 0) {
        ALOGE("Patch downloader failed, wait status=%d", status);
        return 1;
    }
    if (dac && !dac_configured(dac_log)) {
        ALOGE("Analog DAC configuration failed; see %s", dac_log);
        return 1;
    }

    /* Never fake readiness. A successful legacy return is required. */
    if (property_set("hw.fm.init", "1") != 0) {
        ALOGE("Unable to publish hw.fm.init");
        return 1;
    }
    ALOGI("%s completed; hw.fm.init=1", dac ? "Analog DAC configuration" : "Patch download");
    return 0;
}

// SPDX-License-Identifier: GPL-2.0-only
// Start the offline UML kernel without host privilege, even when invoked by root.
#define _GNU_SOURCE
#include <errno.h>
#include <grp.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/prctl.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <unistd.h>

static void fail(const char *what)
{
    perror(what);
    exit(1);
}

static volatile sig_atomic_t child;
static void alarm_expired(int signum)
{
    (void)signum;
    if (child > 0) {
        kill(-child, SIGKILL);
        kill(child, SIGKILL);
    }
    _exit(124);
}

int main(void)
{
    const struct rlimit no_core = {0,0};
    if (setrlimit(RLIMIT_CORE, &no_core) != 0) fail("core limit");
    if (geteuid() == 0) {
        if (setgroups(0, NULL) || setresgid(65534,65534,65534) ||
            setresuid(65534,65534,65534)) fail("drop privileges");
    }
    if (!getuid() || !geteuid() || !getgid() || !getegid() ||
        prctl(PR_SET_NO_NEW_PRIVS,1,0,0,0)) fail("require unprivileged process");
    char *scratch = realpath("scratch", NULL);
    if (!scratch || access(scratch,W_OK|X_OK)) fail("temporary directory");
    if (clearenv() || setenv("HOME",scratch,1) || setenv("TMPDIR",scratch,1) ||
        setenv("PATH","/bin:/usr/bin",1)) fail("environment");
    free(scratch);
    if (signal(SIGALRM,alarm_expired) == SIG_ERR) fail("alarm");
    if (prctl(PR_SET_CHILD_SUBREAPER,1,0,0,0)) fail("subreaper");
    int input[2];
    if (pipe(input)) fail("stdin pipe");
    pid_t pid=fork();
    if (pid<0) fail("fork");
    if (pid==0) {
        close(input[1]);
        if (dup2(input[0],STDIN_FILENO)<0) fail("stdin");
        close(input[0]);
        if (setpgid(0,0)) fail("process group");
        execl("./linux","./linux","mem=512M","initrd=guest.cpio","umid=ipset",
              "con=null","con0=fd:0,fd:1","console=tty0","loglevel=4","panic=-1",(char *)NULL);
        fail("UML");
    }
    close(input[0]);
    child=pid;
    alarm(20);
    int status, ret=1;
    while (1) {
        pid_t w=waitpid(-1,&status,0);
        if (w<0 && errno==EINTR) continue;
        if (w<0 && errno==ECHILD) break;
        if (w<0) fail("waitpid");
        if (w==pid) {
            if (WIFEXITED(status)) ret=WEXITSTATUS(status);
            kill(-pid,SIGKILL);
        }
    }
    alarm(0);
    close(input[1]);
    return ret;
}


<!--
* [dump_env](https://github.com/vjorma/dump_env)
* 
* Copyright (c) 2026 Ville Jorma
* SPDX-License-Identifier: MIT
-->
> [dump_env](https://github.com/vjorma/dump_env)
> 
> Copyright (c) 2026 Ville Jorma

# The MacOS Environment variables

The environment variables (*especially* `PATH` but also `LD_LIBRARY_PATH` and
many others) affect the way your system works in so many ways that sometimes it
may seem confusing and even mysterious.

Understanding the environment is crucial for secure, predictable and
reproducible system administration.

The Posix standard requires that every new process that is started must be given
an environment. In a Unix system this is implemented so that a pointer
(`extern char **environ;`) is given to the newly created process. This pointer
points to an array of null-terminated strings. This array is also called the
environment table. Each string is a name-value pair of format `NAME=VALUE` and
is also called an environment variable.

In this context, the standard doesn't require the environment table to contain
any environment variables: an empty table may be given to a new process. Usually
the given table allready has some values as if the new process inherited it's
parents environment table.

The macOS kernel is not a Unix process and it does not have an environment at
all – not even an empty table.  When the kernel manufactures `launchd` (PID 1),
it explicitly sets launchd's environment pointer to null. That is, `launchd`
starts with an empty environment table.

The environment begins to get populated by `launchd` before it spawns it's first
child process. When the first system daemons, `syslogd` and `opendirectoryd` are
started, `launchd` has allready populated the environment with a minimal
default environment table and each new process gets an environment containing
theese values.

It's important to understand that each process will have their own environment – there's no such thing as a master or system environment - just the contents are
the same for a new process to begin with. When a process modifies it's
environment, it is it's own environment that gets modified and it doesn't have
any effect on other processes' environments.

PATH is set to /usr/bin:/bin:/usr/sbin:/sbin. Where did launchd get this idea? It's hardcoded as a string constant inside /sbin/launchd binary as you can see:

```sh
strings /sbin/launchd | grep "PATH="
```

> PATH=/usr/bin:/bin:/usr/sbin:/sbin


It has been injected there
at compile-time via a C preprocessor macro _PATH_STDPATH from a header file. Just for fun, you
can see it there:

```sh
grep -B 1 _PATH_STDPATH  `xcrun --show-sdk-path`/usr/include/paths.h
```
Apparently they call it "All standard utilities path":

```
/* All standard utilities path. */
#define	_PATH_STDPATH	"/usr/bin:/bin:/usr/sbin:/sbin"
```


when loginwindow has succesfully authenticated the user, launchd populates user-specific defaults HOME, USER,
LOGNAME and SHELL consulted from opendirectory. TMPDIR invented by launchd. SSH_AUTH_SOCK and SECURITYSESSIONID
for sockets.

 and XPC_FLAGS and XPC_SERVICE_NAME
per spawned job. Environment variables matching socket file descriptor numbers are set if a daemon defines
named sockets.

Later PATH is expanded by /usr/libexec/path_helper from /etc/zprofile or /etc/profile. Theese read /etc/paths
and /etc/paths.d/*

future path of /sbin/launchd and empty envp are compiled in XNU kernel binary bsd/kern/kern_exec.c.

header.libsystem_c ( in paths.h

Job-specific variables as .plist files unde /System/Library/LaunchDaemons, /Library/LaunchDaemons and LaunchAgents/




# Environment of a running process

PS lets you see the environment a process started with:

```zsh
ps eww -p PID
```

Unfortunately this doesn't work with any system binaries any more because macOS has introduced application sandboxing and signed system volume.

# The Shell 

When you start a shell - any shell in any way - the environment will look completely different. Even if you don't set any variables in shell startup scripts yourself, the shell certainly does. Even the terminal emulator program you use to start the shell can alter the environment.

# The dump\_env utility

This little app allows you to see the environment as it is before a shell has altered it. Obviously you can't run it from a shell to do that. That's why it builds as a macOS application bundle you can run by double-clicking it in Finder. It needs to be an app and not a single command line binary because when you start a command line binary with Finder, it will start a shell first!

# Building and Installing

See the [BUILDING](BUILDING.md) document.

# References


- POSIX: [Environment variables](https://pubs.opengroup.org/onlinepubs/9799919799/basedefs/V1_chap08.html)
- getenv, putenv, setenv, unsetenv — environment variable functions [getenv(3)](https://manp.gs/mac/3/setenv)
- dot — execute commands in the current environment [dot(2)](https://pubs.opengroup.org/onlinepubs/9799919799/utilities/V3_chap02.html#tag_19_19)



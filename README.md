
<!--
* [dump_env](https://github.com/vjorma/dump_env)
* 
* Copyright (c) 2026 Ville Jorma
* SPDX-License-Identifier: MIT
> [dump\_env](https://github.com/vjorma/dump_env)
> 
> Copyright (c) 2026 Ville Jorma
-->

# Understanding the macOS PATH

This article is a learning in process and it's guaranteed to contain errors.

The environment variables (*especially* `PATH`) affect the way macOS works in
so many ways that sometimes it may seem confusing and even mysterious.

Understanding this is crucial for secure, predictable and reproducible system
administration.

The POSIX standard requires that every new process that is started must be given
an environment. This is implemented so that a pointer (`extern char **environ;`)
is given to the newly created process. This pointer points to a NULL-terminated
array of pointers to strings.  We call this the environment table. Each string
is a name-value pair of the form of `NAME=VALUE` and is called an environment
variable.

In this context, the standard doesn't require the environment table to contain
any environment variables: an empty table (an array whose first and only element
is NULL) may be given to a new process.

In practice, a new process usually starts with a copy of its parent's
environment because standard wrappers (such as `execvp()` and `posix_spawnp()`)
forward `environ` by default.

The macOS kernel is not a Unix process and it does not have an environment of
its own. When the kernel manufactures `launchd` (PID 1), it passes no
environment variables and `launchd` starts with an empty environment
(environ[0] == NULL).

`PATH` is set to `/usr/bin:/bin:/usr/sbin:/sbin`. 
It's hardcoded as a string constant inside /sbin/launchd binary.

```sh
strings /sbin/launchd | grep "PATH="
```

> PATH=/usr/bin:/bin:/usr/sbin:/sbin


It has been injected there at compile-time via a C preprocessor macro 
`_PATH_STDPATH` from a header file. Just for fun, you can see it there:

```sh
grep -B 1 _PATH_STDPATH  `xcrun --show-sdk-path`/usr/include/paths.h
```
Apparently they call it "All standard utilities path":

```
/* All standard utilities path. */
#define`_PATH_STDPATH`"/usr/bin:/bin:/usr/sbin:/sbin"
```


It's important to understand that each process will have their own environment
– there's no such thing the  master or the system environment. It may feel like
that but it's just `launchd` copying it's own environment to the new processes
it creates.

When a process modifies it's environment, it is it's own environment that gets
modified and it doesn't have any effect on other processes' environments.



when loginwindow has succesfully authenticated the user, launchd populates user-specific defaults HOME, USER,
LOGNAME and SHELL consulted from opendirectory. TMPDIR invented by launchd. SSH_AUTH_SOCK and SECURITYSESSIONID
for sockets.

 and XPC_FLAGS and XPC_SERVICE_NAME
per spawned job. Environment variables matching socket file descriptor numbers are set if a daemon defines
named sockets.

Later PATH is expanded by /usr/libexec/path_helper from /etc/zprofile or /etc/profile. Theese read /etc/paths
and /etc/paths.d/*

Job-specific variables as .plist files unde /System/Library/LaunchDaemons, /Library/LaunchDaemons and LaunchAgents/

# Environment of a running process

PS lets you see the environment a process process has been started with:

```zsh
ps eww -p PID
```

Unfortunately this doesn't work with any system binaries any more because macOS
has introduced application sandboxing and signed system volume.

# The Shell

When you start a shell - any shell in any way - the environment will look
very different. Even if you don't set any variables in shell startup scripts
yourself, the shell certainly does. Even the terminal emulator program you use
to start the shell can alter the environment.

# The dump\_env utility

This little app allows you to see the environment as it is before a shell has
altered it. Obviously you can't run it from a shell to do that. That's why it
builds as a macOS application bundle you can run by double-clicking it in
Finder. It needs to be an app and not a single command line binary because when
you start a command line binary with Finder, it will start a shell first!

# Building and Installing

See the [BUILDING](BUILDING.md) document.

# References


- POSIX: [Environment variables](https://pubs.opengroup.org/onlinepubs/9799919799/basedefs/V1_chap08.html)
- getenv, putenv, setenv, unsetenv — environment variable functions [getenv(3)](https://manp.gs/mac/3/setenv)
- dot — execute commands in the current environment [dot(2)](https://pubs.opengroup.org/onlinepubs/9799919799/utilities/V3_chap02.html#tag_19_19)



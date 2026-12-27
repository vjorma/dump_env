
<!--
* [dump_env](https://github.com/vjorma/dump_env)
*
* Copyright (c) 2026 Ville Jorma
* SPDX-License-Identifier: MIT
-->

# Building with Make

## Build

Here are the steps for building the dump_env executable packaged in macOS
or Mac OS X application bundle (an app).

```sh
make
```

I have tested the build on macOS Big Sur 11.7.11 (Intel) and Mac OS X Leopard
10.5.8 (PowerPC) but it should succeed on any version.

## Install

After a succesfull build, the app may be found under directory build. It can be
ran by double-clicking dump_env.app in Finder.

The app can be copied to any location, including the Applications folder.

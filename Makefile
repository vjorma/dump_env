# [dump_env](https://github.com/vjorma/dump_env)
#
# Copyright (c) 2026 Ville Jorma
# SPDX-License-Identifier: MIT
#
SRC       := source/dump_env.c
BUILD_DIR := build
BIN_NAME  := dump_env
BUNDLE    := $(BUILD_DIR)/$(BIN_NAME).app
MACOS     := $(BUNDLE)/Contents/MacOS
BIN       := $(MACOS)/$(BIN_NAME)
PLIST     := $(BUNDLE)/Contents/Info.plist

CC        := cc
CFLAGS    := -Wall -Wextra -O2

.PHONY: all clean

all: $(BUNDLE)

$(BUNDLE): $(BIN) $(PLIST)
	codesign --force --deep --sign - $(BUNDLE)
	@printf '\n'
	@touch $(BUNDLE)

$(BIN): $(SRC)
	@printf '\n'
	mkdir -p $(MACOS)
	$(CC) $(CFLAGS) $< -o $@

$(PLIST):
	@printf '\n'
	mkdir -p $(BUNDLE)/Contents
	@printf 'Generating plist...\n'
	@printf '%s\n' \
		'<?xml version="1.0" encoding="UTF-8"?>' \
		'<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://apple.com">' \
		'<plist version="1.0">' \
		'<dict>' \
		'    <key>CFBundleExecutable</key>' \
		'    <string>$(BIN_NAME)</string>' \
		'    <key>CFBundleIdentifier</key>' \
		'    <string>fi.kapsi.rapsi.dumpenv</string>' \
		'    <key>CFBundlePackageType</key>' \
		'    <string>APPL</string>' \
		'</dict>' \
		'</plist>' > $@

	@printf '\n'
clean:
	@printf '\n'
	rm -rf $(BUILD_DIR)
	@printf '\n'

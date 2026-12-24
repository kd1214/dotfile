PREFIX ?= $(HOME)/.local/bin
TARGET := $(PREFIX)/appearance-watch

.PHONY: all install clean

all: $(TARGET)

$(TARGET): appearance-watch.c
	@mkdir -p $(PREFIX)
	clang -std=c99 -O2 -Wall -Wextra appearance-watch.c -framework CoreFoundation -o $(TARGET)

install: $(TARGET)

clean:
	rm -f $(TARGET)

CXX      ?= g++
CXXFLAGS ?= -O2 -std=c++17 -Wall -Wextra
# Extra flags for non-standard header/library locations, e.g.
#   make GL_CFLAGS="-I/path/to/gl/include" GL_LDFLAGS="-L/path/to/gl/lib"
GL_CFLAGS  ?=
GL_LDFLAGS ?=
LDLIBS     ?= -lX11 -lGL -ldl -pthread

TARGET := BTA
SRC    := BTA.cpp

.PHONY: all clean test smoke web

all: $(TARGET)

$(TARGET): $(SRC)
	$(CXX) $(CXXFLAGS) $(GL_CFLAGS) $< -o $@ $(GL_LDFLAGS) $(LDLIBS)

# Headless simulation checks: 155 assertions, no display needed.
test: $(TARGET)
	./$(TARGET) --test

# GPU integration check: renders 900 scripted frames (needs a display).
smoke: $(TARGET)
	./$(TARGET) --smoke

# Web (phone/browser) build. Requires Emscripten: https://emscripten.org
web:
	./web/build.sh

clean:
	rm -f $(TARGET)

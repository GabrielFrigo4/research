.POSIX:
.SILENT:
MAKEFLAGS += --no-print-directory -s

CXX         = c++
EXT         = cpp
TARGET      = main
INPUT       = input.txt
SRC         = $(TARGET).$(EXT)

STACK_FLAG != case "$$(uname -s 2> "/dev/null")" in *Windows*|*MINGW*|*MSYS*|*CYGWIN*) echo "-Wl,--stack,268435456" ;; *) echo "-Wl,-z,stack-size=268435456" ;; esac
EXE_EXT    != case "$$(uname -s 2> "/dev/null")" in *Windows*|*MINGW*|*MSYS*|*CYGWIN*) echo ".exe" ;; *) echo "" ;; esac
CXXFLAGS    = $(STACK_FLAG) -std=c++23 -O2

EXE         = ./$(TARGET)$(EXE_EXT)

BUNDLE      = python3 ../../bundle.py

.PHONY: all run clean clear clip bundle

all: $(EXE) run

$(EXE): $(SRC)
	$(CXX) $(CXXFLAGS) "$(SRC)" -o "$(EXE)"

run:
	"$(EXE)" < "$(INPUT)"

clean clear:
	rm -f "$(EXE)" "$(EXE).exe"

bundle:
	$(BUNDLE) "$(SRC)"

clip:
	if command -v wl-copy > "/dev/null" 2>&1; then \
		$(BUNDLE) "$(SRC)" | wl-copy; \
	elif command -v xclip > "/dev/null" 2>&1; then \
		$(BUNDLE) "$(SRC)" | xclip -selection clipboard; \
	elif command -v xsel > "/dev/null" 2>&1; then \
		$(BUNDLE) "$(SRC)" | xsel --clipboard --input; \
	elif command -v pbcopy > "/dev/null" 2>&1; then \
		$(BUNDLE) "$(SRC)" | pbcopy; \
	else \
		printf "%s\n" "Erro: nenhuma ferramenta de clipboard encontrada (wl-copy, xclip, xsel, pbcopy)." >&2; \
		exit 1; \
	fi

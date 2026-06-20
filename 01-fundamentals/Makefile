# Build any  <name>.cu  in this directory into an executable  <name>.
#
#   make                  build every .cu in this directory
#   make all              same as `make`
#   make run-<name>       build <name>.cu, then run ./<name>
#   make profile-<name>   build, then  ncu --set full ./<name>
#   make sanitize-<name>  build, then  compute-sanitizer ./<name>
#   make clean            remove all built binaries
#
# GB10 is sm_121 (consumer Blackwell). sm_120 is binary-compatible and is
# the safest default; switch ARCH to sm_121a only for arch-specific features.

NVCC    := nvcc
ARCH    := sm_120
NVFLAGS := -arch=$(ARCH) -O2 -std=c++17 -I../common

# foo.cu, bar.cu  ->  foo bar
SRCS := $(wildcard *.cu)
BINS := $(SRCS:.cu=)

.DEFAULT_GOAL := all
.PHONY: all clean

all: $(BINS)

# Pattern rule: foo.cu -> foo. Has a prerequisite, so it is NOT a
# match-anything rule and stays valid even with zero .cu files present.
%: %.cu
	$(NVCC) $(NVFLAGS) $< -o $@

# run-/profile-/sanitize- depend on the same-named binary, so the binary
# is (re)built first. These have no backing file, so they always re-run.
run-%: %
	./$<

profile-%: %
	ncu --set full ./$<

sanitize-%: %
	compute-sanitizer ./$<

clean:
	$(if $(BINS),$(RM) $(BINS))

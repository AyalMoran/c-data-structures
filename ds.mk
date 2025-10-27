.SECONDARY:
# ====== Directories ======
SRC_DIR := src
INC_DIR := inc
TEST_DIR := test
BIN_DIR := bin
DEBUG_DIR := $(BIN_DIR)/debug
RELEASE_DIR := $(BIN_DIR)/release
DEPDIR := .deps

# ====== Compiler flags ======
CC := gcc
CFLAGS := -ansi -Wall -Wextra -pedantic-errors -fPIC -I$(INC_DIR)
DEBUG_CFLAGS := $(CFLAGS) -g 
RELEASE_CFLAGS := $(CFLAGS) -O2
LDFLAGS := -shared 
DEPFLAGS = -MM -MT $@ $(DEPDIR)/$*.d

# ====== Files ======
SRC_FILES := $(wildcard $(SRC_DIR)/*.c)

DEBUG_OBJS := $(patsubst $(SRC_DIR)/%.c, $(DEBUG_DIR)/%.o, $(SRC_FILES))
RELEASE_OBJS := $(patsubst $(SRC_DIR)/%.c, $(RELEASE_DIR)/%.o, $(SRC_FILES))

TEST_FILES := $(wildcard $(TEST_DIR)/*_test.c)
TEST_NAMES := $(patsubst $(TEST_DIR)/%_test.c, %, $(TEST_FILES))
TEST_BINS := $(patsubst %, $(DEBUG_DIR)/%, $(TEST_NAMES))

COMPILE.c = $(CC) $(DEPFLAGS) $(CFLAGS) -c

.PHONY: all debug release test clean run $(TEST_NAMES)

all: debug release

debug: $(DEBUG_DIR)/lib%.so

release: $(RELEASE_DIR)/lib%.so

test: $(TEST_BINS) 

run: test
	@for bin in $(TEST_BINS); do \
		echo "Running $$bin..."; \
		./$$bin || exit 1; \
	done

$(BIN_DIR)/%.o : %.c
$(BIN_DIR)/%.o : $(SRC_DIR)%.c $(DEPDIR)/%.d | $(DEPDIR)
		$(COMPILE.c) $(OUTPUT_OPTION) $<

$(TEST_NAMES): %: $(DEBUG_DIR)/%
	@echo "Running $@..."
	@$^

$(DEBUG_DIR)/%.o: $(SRC_DIR)/%.c | $(DEBUG_DIR)
	$(CC) $(DEBUG_CFLAGS) -c $< -o $@

$(RELEASE_DIR)/%.o: $(SRC_DIR)/%.c | $(RELEASE_DIR)
	$(CC) $(RELEASE_CFLAGS) -c $< -o $@

$(DEBUG_DIR)/lib%.so: $(DEBUG_OBJS)
	$(CC) $(LDFLAGS) -o $@ $^

$(RELEASE_DIR)/lib%.so: $(RELEASE_OBJS)
	$(CC) $(LDFLAGS) -o $@ $^

$(DEBUG_DIR)/%: $(TEST_DIR)/%_test.c $(DEBUG_DIR)/lib%.so | $(DEBUG_DIR)
	$(CC) $(DEBUG_CFLAGS) -Wl,-rpath=$(DEBUG_DIR) -o $@ $< -L$(DEBUG_DIR) -l$*

# make sure output dirs exist
$(DEBUG_DIR) $(RELEASE_DIR):
	mkdir -p $@

$(DEPDIR): ; @mkdir -p $@

DEPFILES := $(SRCS:%.c=$(DEPDIR)/%.d)
$(DEPFILES):

include $(wildcard $(DEPFILES))

clean:
	rm -rf $(BIN_DIR)
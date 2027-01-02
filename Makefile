CXX := g++
CXXFLAGS := -Wall -Wextra -O2 -g -Iinclude

BUILD_DIR := build
SRC_DIR := src
INC_DIR := include
TEST_DIR := tests

SERVER :=  $(BUILD_DIR)/server
CLIENT := $(BUILD_DIR)/client
TEST_AVL := $(BUILD_DIR)/test_avl
TEST_OFF := $(BUILD_DIR)/test_offset
TEST_HEAP := $(BUILD_DIR)/test_heap
WRITE_BIN := $(BUILD_DIR)/server_write_test

CORE_OBJS := $(BUILD_DIR)/$(SRC_DIR)/hashtable.o \
             $(BUILD_DIR)/$(SRC_DIR)/avl.o \
             $(BUILD_DIR)/$(SRC_DIR)/zset.o \
			 $(BUILD_DIR)/$(SRC_DIR)/heap.o

.PHONY: all strace test test-cmds test-timers test-write clean

all: $(SERVER) $(CLIENT) $(TEST_AVL) $(TEST_OFF) $(TEST_HEAP)

$(BUILD_DIR)/$(SRC_DIR)/%.o: $(SRC_DIR)/%.cpp
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) -c $< -o $@

$(SERVER): server.cpp $(CORE_OBJS)
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) $^ -o $@

# Dedicated test binary: renames server.cpp's main() and enables the write-timeout hook
$(WRITE_BIN): server.cpp $(CORE_OBJS)
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) -Dmain=server_main -DTEST_WRITE_TIMEOUT -c server.cpp -o $(BUILD_DIR)/server_write_test.o
	$(CXX) $(CXXFLAGS) $(TEST_DIR)/write_timeout_main.cpp $(BUILD_DIR)/server_write_test.o $(CORE_OBJS) -o $@

$(CLIENT): client.cpp
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) $^ -o $@

$(TEST_AVL): $(TEST_DIR)/test_avl.cpp $(BUILD_DIR)/$(SRC_DIR)/avl.o
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) $^ -o $@

$(TEST_OFF): $(TEST_DIR)/test_offset.cpp $(BUILD_DIR)/$(SRC_DIR)/avl.o
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) $^ -o $@

$(TEST_HEAP): $(TEST_DIR)/test_heap.cpp $(BUILD_DIR)/$(SRC_DIR)/heap.o
	@mkdir -p $(dir $@)
	$(CXX) $(CXXFLAGS) $^ -o $@

strace: $(SERVER)
	strace $(SERVER) >/dev/null

test: all test-cmds test-timers test-write

# trap ... EXIT: Guarantees ./server is killed as soon as python3 ./test_cmds.py finishes or asserts, 
# so the next make test starts with an empty g_data.db
# sleep 0.2: Gives the socket a moment to bind() and listen() before Python connects 
# (if your ./server takes longer to start, you can replace that with a tiny port-ready retry loop in the shell snippet).
test-cmds: $(SERVER) $(CLIENT) $(TEST_AVL) $(TEST_OFF) $(TEST_HEAP)
	$(TEST_AVL)
	$(TEST_OFF)
	$(TEST_HEAP)
	@$(SERVER) >/tmp/redis_test_cmds.log 2>&1 & \
	SERVER_PID=$$!; \
	trap 'kill $$SERVER_PID 2>/dev/null || true; wait $$SERVER_PID 2>/dev/null || true' EXIT; \
	sleep 0.2; \
	CLIENT_BIN=$(CLIENT) SERVER_BIN=$(SERVER) python3 $(TEST_DIR)/test_cmds.py

test-timers: $(SERVER)
	@$(SERVER) >/tmp/redis_test_timers.log 2>&1 & \
	SERVER_PID=$$!; \
	trap 'kill $$SERVER_PID 2>/dev/null || true; wait $$SERVER_PID 2>/dev/null || true' EXIT; \
	sleep 0.2; \
	python3 $(TEST_DIR)/test_timers.py

test-write: $(WRITE_BIN)
	@$(WRITE_BIN) >/tmp/redis_test_write.log 2>&1 & \
	SERVER_PID=$$!; \
	trap 'kill $$SERVER_PID 2>/dev/null || true; wait $$SERVER_PID 2>/dev/null || true' EXIT; \
	sleep 0.2; \
	python3 $(TEST_DIR)/test_write_timeout.py

clean:
	rm -rf $(BUILD_DIR) /tmp/redis_test_*.log
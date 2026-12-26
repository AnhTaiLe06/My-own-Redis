CC = g++
CFLAGS = -Wall -Wextra -O2 -g
SRC = server client test_avl test_offset

.PHONY: all strace test clean

all: $(SRC)

strace:
	strace ./server >/dev/null

server: server.cpp hashtable.cpp avl.cpp zset.cpp
	$(CC) $(CFLAGS) $^ -o $@

client: client.cpp
	$(CC) $(CFLAGS) $^ -o $@

test_avl: test_avl.cpp avl.cpp
	$(CC) $(CFLAGS) $^ -o $@

test_offset: test_offset.cpp avl.cpp
	$(CC) $(CFLAGS) $^ -o $@

# trap ... EXIT: Guarantees ./server is killed as soon as python3 ./test_cmds.py finishes or asserts, 
# so the next make test starts with an empty g_data.db
# sleep 0.2: Gives the socket a moment to bind() and listen() before Python connects 
# (if your ./server takes longer to start, you can replace that with a tiny port-ready retry loop in the shell snippet).
test: all
	./test_avl
	./test_offset
	@./server >/tmp/redis_test_server.log 2>&1 & \
	SERVER_PID=$$!; \
	trap 'kill $$SERVER_PID 2>/dev/null || true; wait $$SERVER_PID 2>/dev/null || true' EXIT; \
	sleep 0.2; \
	python3 ./test_cmds.py

clean:
	rm -f $(SRC) test
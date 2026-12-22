CC = g++
CFLAGS = -Wall -Wextra -O2 -g
SRC = server client test

all: $(SRC)

strace:
	strace ./server >/dev/null

server: server.cpp hashtable.cpp avl.cpp
	$(CC) $(CFLAGS) $^ -o $@

client: client.cpp
	$(CC) $(CFLAGS) $^ -o $@

test: test_avl.cpp avl.cpp
	$(CC) $(CFLAGS) $^ -o $@

clean:
	rm -f $(SRC)
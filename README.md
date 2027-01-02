# My Own Redis

A C++ Redis-like server implementation featuring a nonblocking event loop, intrusive data structures, sorted sets (`zset` backed by an AVL tree and hash table), connection idle/read/write timers, and heap-based key expiration (TTL).

## Project Structure

```text
.
├── Makefile
├── README.md
├── server.cpp
├── client.cpp
├── include/          # Header files
├── src/              # Implementation files (.cpp)
├── tests/            # Unit, command, timer, and write-timeout tests
└── build/            # Generated binaries, objects, and test server binary
```

## Usage

### 1. Generate executable files by make all
```
make all
```

### 2. Start the server for receiving messages 
```
./build/server
```

### 3. Send client requests

#### Get the value for a key
```
./build/client get something
```

#### Set a value for a key
```
./build/client set something 1
```

#### List all keys in the database
```
./build/client keys
```

#### Delete a key from the database
```
./build/client del something
```

#### Set a TTL (in milliseconds) on a key
```
./build/client pexpire something 5000
```

#### Get remaining TTL (in milliseconds) for a key (`-1` = no TTL, `-2` = missing)
```
./build/client pttl something
```

#### Add or update a member score in a sorted set
```
./build/client zadd leaderboard 100 alice
```

#### Get the score of a member in a sorted set
```
./build/client zscore leaderboard alice
```

#### Remove a member from a sorted set
```
./build/client zrem leaderboard alice
```

#### Range-query a sorted set starting from `(score, name)` with offset and limit
```
./build/client zquery leaderboard 100 alice 0 10
```

## Makefile Usage

### Build all binaries (`build/server`, `build/client`, `build/test_avl`, `build/test_offset`, `build/test_heap`)
```
make all
```

### Run the full test suite (`test-cmds`, `test-timers`, `test-write`)
```
make test
```

Run individual test targets
```
make test-cmds     # Unit tests + tests/test_cmds.py
make test-timers   # tests/test_timers.py against build/server
make test-write    # Builds server_write_test (-Dmain=server_main -DTEST_WRITE_TIMEOUT) and runs tests/test_write_timeout.py
```

Inspect server syscalls
```
make strace
```

### Clean build artifacts and test logs
```
make clean
```

## Testing Notes

* `tests/test_cmds.py` defaults to `build/client` (and honors `CLIENT_BIN` if overridden).
* `tests/test_heap.cpp` links against `build/src/heap.o` to verify min-heap updates, deletions, and index tracking.
* `make test-write` compiles a test-only server wrapper (`tests/write_timeout_main.cpp`) with `-Dmain=server_main -DTEST_WRITE_TIMEOUT` so stalled-write timeout handling can be verified without altering normal `build/server` behavior.
* Server logs from `make test` targets are written to `/tmp/redis_test_*.log` (or `.out`/`.err`).
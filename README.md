# My Own Redis

I built a Redis server which can receive a message from a client and send a message back

---

## Usage

### 1. Generate executable files by make all
```
make all
```

### 2. Start the server for receiving messages 
```
./server
```

### 3. Start the client request with the command formats (get, set, del, keys)

#### get the value from key (something)
```
./client get something
```

#### set the value (1) for key (something)
```
./client set something 1
```

#### delele the key (something) from the database
```
./client del something
```

#### return all the keys from the database
```
./client keys
```

#### add or update a member score in a sorted set
```
./client zadd leaderboard 100 alice
```

#### get the score of a member in a sorted set
```
./client zscore leaderboard alice
```

#### remove a member from a sorted set
```
./client zrem leaderboard alice
```

#### range-query a sorted set starting from (score, name) with offset and limit
```
./client zquery leaderboard 100 alice 0 10
```

## Makefile Usage

### Create executable files
```
make all
```

### Run all the tests for the codes
```
make test
```

### Clear all the executable files
```
make clean
```
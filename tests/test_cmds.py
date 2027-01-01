#!/usr/bin/env python3

import os
from pathlib import Path
import shlex
import subprocess

ROOT_DIR = Path(__file__).resolve().parent.parent
CLIENT_BIN = os.environ.get("CLIENT_BIN", str(ROOT_DIR / "build" / "client"))

CASES = r'''
$ ./client zscore asdf n1
(nil)
$ ./client zquery xxx 1 asdf 1 10
(arr) len=0
(arr) end
$ ./client zadd zset 1 n1
(int) 1
$ ./client zadd zset 2 n2
(int) 1
$ ./client zadd zset 1.1 n1
(int) 0
$ ./client zscore zset n1
(double) 1.1
$ ./client zquery zset 1 "" 0 10
(arr) len=4
(str) n1
(double) 1.1
(str) n2
(double) 2
(arr) end
$ ./client zquery zset 1.1 "" 1 10
(arr) len=2
(str) n2
(double) 2
(arr) end
$ ./client zquery zset 1.1 "" 2 10
(arr) len=0
(arr) end
$ ./client zrem zset adsf
(int) 0
$ ./client zrem zset n1
(int) 1
$ ./client zquery zset 1 "" 0 10
(arr) len=2
(str) n2
(double) 2
(arr) end
'''

cmds = []
outputs = []
lines = CASES.splitlines()
for x in lines:
    x = x.strip()
    if not x:
        continue
    if x.startswith('$ '):
        raw_cmd = x[2:]
        if raw_cmd.startswith('./client '):
            raw_cmd = f'{shlex.quote(CLIENT_BIN)} ' + raw_cmd[len('./client '):]
        cmds.append(raw_cmd)
        outputs.append('')
    else:
        outputs[-1] = outputs[-1] + x + '\n'

assert len(cmds) == len(outputs)
for cmd, expect in zip(cmds, outputs):
    out = subprocess.check_output(shlex.split(cmd)).decode('utf-8')
    assert out == expect, f'cmd:{cmd} out:{out} expect:{expect}'
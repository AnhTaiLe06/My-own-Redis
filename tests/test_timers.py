import socket
import struct
import time

HOST = "127.0.0.1"
PORT = 1234


def send_cmd(sock: socket.socket, *parts: str) -> None:
    body = struct.pack("<I", len(parts))
    for part in parts:
        raw = part.encode("utf-8")
        body += struct.pack("<I", len(raw)) + raw
    sock.sendall(struct.pack("<I", len(body)) + body)


def recv_frame(sock: socket.socket) -> bytes:
    header = b""
    while len(header) < 4:
        chunk = sock.recv(4 - len(header))
        if not chunk:
            return b""
        header += chunk
    (length,) = struct.unpack("<I", header)
    body = b""
    while len(body) < length:
        chunk = sock.recv(length - len(body))
        if not chunk:
            return b""
        body += chunk
    return header + body


def test_idle_disconnect() -> None:
    with socket.create_connection((HOST, PORT), timeout=10) as s:
        s.settimeout(10)
        time.sleep(6)
        assert s.recv(1024) == b"", "expected idle connection to close after timeout"


def test_partial_read_timeout() -> None:
    with socket.create_connection((HOST, PORT), timeout=10) as s:
        s.settimeout(10)
        # Advertise a 100-byte payload, only send 3 bytes.
        s.sendall(struct.pack("<I", 100) + b"abc")
        time.sleep(6)
        assert s.recv(1024) == b"", "expected stalled read connection to close"


def test_active_refresh() -> None:
    with socket.create_connection((HOST, PORT), timeout=10) as s:
        s.settimeout(5)
        for i in range(3):
            send_cmd(s, "zadd", "myzset", "1.5", f"k{i}")
            frame = recv_frame(s)
            assert len(frame) > 4, "expected valid response frame"
            time.sleep(2)


if __name__ == "__main__":
    test_idle_disconnect()
    test_partial_read_timeout()
    test_active_refresh()
    print("test_timers.py: OK")

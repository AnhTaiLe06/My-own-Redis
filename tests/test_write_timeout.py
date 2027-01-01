import socket
import time

HOST = "127.0.0.1"
PORT = 1234


def main() -> None:
    with socket.create_connection((HOST, PORT), timeout=10) as s:
        s.settimeout(10)
        # Do not read; server_write_test arms want_write + write_idle_list.
        time.sleep(3)
        data = s.recv(1024)
        assert data == b"", f"expected EOF on write timeout, got {data!r}"
    print("test_write_timeout.py: OK")


if __name__ == "__main__":
    main()
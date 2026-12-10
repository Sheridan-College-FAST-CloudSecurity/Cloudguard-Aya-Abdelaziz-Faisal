# Try 3 dangerous syscalls inside the container. The seccomp profile must block them.
import ctypes, os

libc = ctypes.CDLL(None, use_errno=True)

tests = [
    ("unshare", lambda: libc.unshare(0x20000)),
    ("mount", lambda: libc.mount(b"none", b"/tmp", b"tmpfs", 0, None)),
    ("ptrace", lambda: libc.ptrace(0, 0, 0, 0)),
]

for name, call in tests:
    if call() == -1:
        print(name, "-> BLOCKED:", os.strerror(ctypes.get_errno()))
    else:
        print(name, "-> ALLOWED")

# CloudGuard Troubleshooting Log (Containers)

Problems we hit while building and testing the containers, what caused them, and how we fixed them.

## 1. Gateway health check failed (Task 1)
- **Problem:** the gateway container stayed `unhealthy`.
- **Cause:** the health check used `http://localhost:8080/health`. In the Alpine image, `localhost` goes to the IPv6 address `::1`, but nginx listens on IPv4 only.
- **Fix:** use `http://127.0.0.1:8080/health` in the Dockerfile and in the Compose health check.

## 2. Compose rejected the process limit (Task 4)
- **Problem:** `docker compose up` failed with "can't set distinct values" for the process limit.
- **Cause:** `pids_limit` and `deploy.resources.limits.pids` were both set, with different values.
- **Fix:** keep only one way to set the limits (`cpus`, `mem_limit`, `pids_limit: 100` on each service).

## 3. MySQL was unhealthy on the first start (Task 5)
- **Problem:** findings-api never started, because mysql was marked `unhealthy`.
- **Cause:** on the first start, MySQL creates the database, which takes longer than 3 health checks.
- **Fix:** add `start_period: 120s` to the mysql health check.

## 4. Container did not start with the seccomp profile: fstatfs (Task 3)
- **Problem:** `fstatfs ... operation not permitted` when the container started.
- **Cause:** Docker (runc) itself needs some syscalls before our program starts, and Compose reused the old container.
- **Fix:** add the syscalls from the Assignment 3 profile, and start with `docker compose up -d --force-recreate`.

## 5. Python failed to start: socketpair (Task 3)
- **Problem:** findings-api crashed at start with an error about `_ssock` / `socketpair`.
- **Cause:** our first strace started after the program was already running, so it missed the startup syscalls.
- **Fix:** trace the full startup in a temporary container without seccomp, and add the missing syscalls.

## 6. Scanner crashed at time.sleep (Task 3)
- **Problem:** `PermissionError: [Errno 1] Operation not permitted` at `time.sleep(INTERVAL)`.
- **Cause:** `clock_nanosleep` was not in the profile. Our trace never reached the sleep, because the AWS lab keys had expired and the scan stopped early.
- **Fix:** add `clock_nanosleep` and `nanosleep` to the scanner profile.

## 7. Scanner could not reach AWS under seccomp (Task 3)
- **Problem:** `Could not connect to the endpoint URL: "https://ec2.us-east-1.amazonaws.com/"`.
- **Cause:** the profile blocked `sendmmsg` (needed for DNS) and `getpeername` (needed for TLS). We proved it by adding one syscall at a time in a test container.
- **Fix:** add the network syscalls to the scanner profile. After that the scanner sent its findings (`201`).

## 8. Tests failed when run from PowerShell (Task 7)
- **Problem:** "findings-api cannot reach the internet", but the internet worked.
- **Cause:** Git Bash on Windows changes paths like `/dev/null` into Windows paths, so `curl -o /dev/null` inside the container failed (exit code 23).
- **Fix:** add `export MSYS_NO_PATHCONV=1` at the top of `tests/isolation_tests.sh` (no effect on Linux).

## 9. findings-api could not shut down cleanly on EC2 (Task 3)
- **Problem:** in CloudWatch, when the old host was terminated, findings-api logged `PermissionError: [Errno 1] Operation not permitted` at `signal.raise_signal` during shutdown.
- **Cause:** on `docker stop`, uvicorn catches SIGTERM and then sends the signal again to itself. Python does this with the `tgkill` syscall, and `tgkill` was not in the findings-api profile, because our trace never stopped the container.
- **Fix:** add `tgkill` to `seccomp/findings-api.json`. We tested it with `python -c "import signal; signal.raise_signal(signal.SIGTERM)"` under the old and the new profile: the error is gone.

## 10. Gateway seccomp profile: the container did not start, then responses were empty (Bonus)
- **Problem 1:** with the first gateway profile the container did not start: `reopen exec fifo ... statx ... operation not permitted`, then `readlinkat ... operation not permitted`.
- **Cause 1:** Docker (runc) needs some syscalls to start the container after the profile is applied. Our strace only saw nginx, not runc.
- **Fix 1:** add `statx`, `readlinkat` and `futex`, one at a time, and start again after each one.
- **Problem 2:** the gateway was healthy, but `/api/health` returned 200 with an empty body, and the nginx log showed `readv() failed (1: Operation not permitted) while reading upstream`.
- **Cause 2:** nginx uses `readv` to read bigger answers from findings-api. Our traced requests were too small to need it.
- **Fix 2:** add `readv`. We now check the body of the answer, not only the status code: 300 requests, all 200 with the full body.

## 11. Distroless findings-api: the tests could not run inside it (Bonus)
- **Problem:** the isolation tests failed for findings-api: `exec: "id": executable file not found`, and the same for `unshare` and `curl` (health check).
- **Cause:** a distroless image has only Python: no shell, no `id`, no `unshare`, no `curl`.
- **Fix:** the health check uses Python (`urllib.request`), and the tests ask Python for the user id and call the `unshare` syscall with `ctypes` when the command is missing. The builder stage uses Python 3.13, the same version as the distroless image, so the compiled packages work.

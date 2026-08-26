# Task 2 — Automate Local Project Setup

## Objective

The objective of this task was to automate the local setup and execution of the Gitea project using a shell script, without Docker or manually running each setup command.

## Environment

* Operating System: Ubuntu on WSL2
* Architecture: Linux ARM64
* Go: 1.27.0
* GNU Make: 4.3
* Git: 2.43.0
* Gitea: Built from source
* Local server port: 3000

## Implementation

Created an executable shell script named `setup.sh`.

The script performs the following operations:

1. Verifies that it is being executed from the Gitea project directory.
2. Checks that the required tools are installed:

   * Go
   * Make
   * Git
3. Displays the installed dependency versions.
4. Builds Gitea from source using `make build`.
5. Verifies that the Gitea binary was successfully created and is executable.
6. Checks whether port 3000 is already in use.
7. Stops with a clear error message if port 3000 is occupied.
8. Starts the Gitea web server.
9. Displays the local Gitea URL.
10. Keeps the server process running while the setup script is active.

## Error Handling

The script uses Bash strict mode:

```bash
set -Eeuo pipefail
```

It also includes an error handler that reports the failed command, line number, and exit code.

Specific validation was added for:

* Incorrect project directory
* Missing required tools
* Failed Gitea build
* Missing Gitea binary
* Non-executable Gitea binary
* Port 3000 already being occupied
* Missing tools required for port checking

## Testing Performed

### 1. Successful setup

The script successfully:

* Verified the Gitea project directory.
* Detected the required tools.
* Displayed their versions.
* Built Gitea from source.
* Verified the generated binary.
* Started Gitea on port 3000.

The running server was independently verified using:

```bash
ss -ltnp | grep ':3000'
```

The result confirmed that Gitea was listening on port 3000.

The web server was also verified using:

```bash
curl -I http://localhost:3000
```

The server returned:

```text
HTTP/1.1 200 OK
```

### 2. Port conflict test

With Gitea already running on port 3000, the script was executed again.

The script correctly detected that port 3000 was occupied and stopped with an error message instead of starting another Gitea instance.

### 3. Incorrect directory test

The script was executed from `/tmp`.

It correctly detected that it was not being run from the Gitea project directory and stopped before attempting the build.

### 4. Missing dependency test

The script was executed with a restricted `PATH` that excluded Go.

It correctly reported that Go was not available and stopped before attempting the build.

### 5. ShellCheck validation

The script was checked using ShellCheck:

```bash
shellcheck setup.sh
```

No warnings or errors were reported.

## Running the Automation

From the Gitea project directory:

```bash
./setup.sh
```

After successful execution, Gitea is available at:

```text
http://localhost:3000
```

## Docker

Docker was not used for this task. Gitea was built and executed directly from source using the local development environment.

## Result

The local Gitea setup process was successfully automated with `setup.sh`. The script validates the environment, builds Gitea, verifies the binary, checks port availability, starts the web server, and provides clear status and error messages.

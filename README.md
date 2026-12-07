# sftp-upload

Example code to upload files to the Dreamdata Platform custom CRM SFTP server, `ftp.dreamdata.io` on port 22.

If you have any specific requirements, you will need to modify the code to suit your needs.

Source code is available in [Go](main.go), [Python](main.py) and as an [OpenSSH script](examples/upload-openssh.sh).

## Post-quantum key exchange

The server negotiates the hybrid post-quantum key exchange `mlkem768x25519-sha256` (ML-KEM-768 combined with X25519). These clients negotiate it with the server:

| Client | Version that negotiates `mlkem768x25519-sha256` |
|---|---|
| Go CLI and script in this repository | As shipped: Go 1.24 or later, `golang.org/x/crypto` v0.45.0 |
| Python script in this repository | `paramiko` 5.1.0 with `cryptography` 51.0.1, as pinned in [requirements.txt](requirements.txt) |
| OpenSSH `sftp` and `scp` | 10.0 or later by default; 9.9 or later with [examples/upload-openssh.sh](examples/upload-openssh.sh) |

The server's host keys are pinned in [known_hosts](known_hosts). The ed25519 key fingerprint is `SHA256:Wv5/Mc1pj2wzuU30JufZotiHXfEzo9NiJ2w9jvt2Kjg`.

## Usage

### 1. Check your client version

- Go: `go version` prints 1.24 or later.
- Python: Python 3.9 or later. The script installs the pinned `paramiko` and `cryptography` versions when they are missing or different.
- OpenSSH: `ssh -V` prints `OpenSSH_9.9` or later.

### 2. Get the code

You can install the Go CLI:
```bash
$ go install github.com/dreamdata-io/sftp-upload@latest
```

or clone the repository and run a script directly:
```bash
$ git clone https://github.com/dreamdata-io/sftp-upload
$ cd sftp-upload
```

### 3. Upload

Each client asks for the SFTP password, the same one you get on the Dreamdata Platform. The password is never read from the command line.

- with the Go CLI:
```bash
$ sftp-upload -username <username> path/to/file_1.csv path/to/dir
```
- with the Go script:
```bash
$ go run main.go -username <username> path/to/file_1.csv path/to/dir
```
- with the Python script:
```bash
$ python main.py -username <username> path/to/file_1.csv path/to/dir
```
- with OpenSSH, one or more files:
```bash
$ examples/upload-openssh.sh <username> path/to/file_1.csv path/to/file_2.csv
```

The Go and Python clients accept multiple files and directories, and upload the supported files (`.csv`, `.jsonl`, `.ndjson`, `.parquet`) in them.

For each directory they ask you to confirm the upload:
```
> You will upload all files in path/to/dir. Continue? (y/[n])
```

Type `y` to confirm. Anything else skips the directory. The `--no-prompt` flag skips all directory prompts:
```bash
$ sftp-upload -username <username> --no-prompt path/to/file_1.csv path/to/dir
```

### 4. Verify the key exchange

The upload in step 3 prints the negotiated key exchange:

- Go and Python: `Key exchange: mlkem768x25519-sha256`
- OpenSSH: `debug1: kex: algorithm: mlkem768x25519-sha256`

To check an OpenSSH client without uploading, run:
```bash
$ ssh -v -o BatchMode=yes -o KexAlgorithms=mlkem768x25519-sha256 -p 22 <username>@ftp.dreamdata.io true 2>&1 | grep 'kex: algorithm'
debug1: kex: algorithm: mlkem768x25519-sha256
```

`BatchMode=yes` stops before the password, so the check ends with `Permission denied`. The server temporarily blocks addresses with repeated failed sign-ins, so run the check once.

## License

[MIT](LICENSE)

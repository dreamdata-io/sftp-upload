#!/usr/bin/env bash
set -euo pipefail

host=ftp.dreamdata.io
port=22
kex=mlkem768x25519-sha256,sntrup761x25519-sha512,curve25519-sha256
known_hosts="$(cd "$(dirname "$0")/.." && pwd)/known_hosts"

usage() { echo "Usage: $0 <username> <file> [<file> ...]" >&2; exit 1; }
[ $# -ge 2 ] || usage
username=$1; shift

files=()
for file in "$@"; do
  if [ ! -f "$file" ]; then echo "Not a file: $file" >&2; exit 1; fi
  case $file in /*) files+=("$file") ;; *) files+=("./$file") ;; esac
done

scp -s -v -o KexAlgorithms="$kex" -o UserKnownHostsFile="$known_hosts" \
  -o StrictHostKeyChecking=yes -o PreferredAuthentications=password,keyboard-interactive \
  -P "$port" -- "${files[@]}" "$username@$host:" 2> >(awk '!/^debug[0-9]: / || /kex: algorithm|Server host key|Authenticated/' >&2)

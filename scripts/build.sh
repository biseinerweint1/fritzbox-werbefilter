#!/bin/bash
# Baut eine reine Werbe-Domainliste (ein Domain pro Zeile, Wildcard) fuer den
# FRITZ!OS-DNS-Filter aus den Werbeserver-Abschnitten von EasyList und EasyList Germany.
# Bewusst NICHT enthalten: EasyPrivacy (Tracking), Malware-, Social- oder Telemetrie-Listen.
# Aufruf: scripts/build.sh <ausgabedatei>
set -euo pipefail
OUT=${1:-fritzbox-werbung.txt}
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
EL=https://raw.githubusercontent.com/easylist/easylist/master/easylist
DE=https://raw.githubusercontent.com/easylist/easylistgermany/master/easylistgermany
for f in easylist_adservers easylist_adservers_popup easylist_thirdparty; do curl -fsSL -m 60 -o "$TMP/$f.txt" "$EL/$f.txt"; done
for f in easylistgermany_adservers easylistgermany_adservers_popup easylistgermany_thirdparty; do curl -fsSL -m 60 -o "$TMP/$f.txt" "$DE/$f.txt"; done
{
  # Werbeserver: reine Domainregeln, auch mit $popup/$third-party/$document (keine seitenbezogenen domain=-Regeln)
  cat "$TMP"/easylist_adservers.txt "$TMP"/easylist_adservers_popup.txt "$TMP"/easylistgermany_adservers.txt "$TMP"/easylistgermany_adservers_popup.txt \
   | grep -E '^\|\|[a-z0-9.-]+\^(\$(popup|third-party|document)(,(popup|third-party|document))*)?$' || true
  # Drittanbieter-Werbung: nur Regeln, die einen kompletten Host sperren (keine Pfade)
  cat "$TMP"/easylist_thirdparty.txt "$TMP"/easylistgermany_thirdparty.txt | grep -E '^\|\|[a-z0-9.-]+\^$' || true
} | sed -E 's/^\|\|//;s/\^.*$//' > "$TMP/rules"
# Eigene Ergaenzungen (ergaenzungen.txt im Repo-Hauptordner)
HERE=$(cd "$(dirname "$0")/.." && pwd)
{ cat "$TMP/rules"; grep -vE '^\s*(#|$)' "$HERE/ergaenzungen.txt" 2>/dev/null || true; } \
 | tr -d ' \r' | tr 'A-Z' 'a-z' | grep -E '\.[a-z0-9-]+$' | sort -u > "$TMP/raw"
# Subdomains entfernen, wenn die uebergeordnete Domain schon gesperrt ist (Wildcard-Abgleich)
awk -F. '{print NF"\t"$0}' "$TMP/raw" | sort -n | cut -f2 | awk '
{ n=split($0,p,"."); keep=1; s=p[n]; for(i=n-1;i>=2;i--){ s=p[i]"."s; if(s in seen){keep=0;break} } if(keep){seen[$0]=1; print} }' | sort > "$TMP/dom"
N=$(wc -l < "$TMP/dom")
if [ "$N" -lt 20000 ]; then echo "Zu wenige Eintraege ($N), Abbruch" >&2; exit 1; fi
{
  echo "# Titel: Nur-Werbung-Filterliste fuer FRITZ!Box (FRITZ!OS 8.50+ DNS-Filter)"
  echo "# Quelle: Werbeserver-Abschnitte von EasyList + EasyList Germany (https://easylist.to), Lizenz GPLv3 / CC BY-SA 3.0, plus ergaenzungen.txt"
  echo "# Inhalt: nur Werbung. Kein Tracking, keine Malware, kein Social-Media-Blocking."
  echo "# Format: eine Domain pro Zeile, Subdomains werden mitgesperrt"
  echo "# Stand: $(date -u '+%Y-%m-%d %H:%M UTC')"
  echo "# Eintraege: $N"
  cat "$TMP/dom"
} > "$OUT"
echo "$OUT: $N Domains"

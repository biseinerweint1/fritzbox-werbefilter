# Nur-Werbung-Filterliste für die FRITZ!Box

`fritzbox-werbung.txt` sperrt rund 49.500 Werbe-Domains (Subdomains inklusive) und nichts anderes.

## Woher die Liste kommt

Sie wird aus den Werbeserver-Abschnitten von **EasyList** und **EasyList Germany** gebaut (`scripts/build.sh`).
Das sind die Listen, die auch uBlock Origin und Adblock Plus für Werbung nutzen. Bewusst nicht enthalten:
EasyPrivacy (Tracking), Malware-/Phishing-Listen, Social-Media- oder Telemetrie-Listen.
Übernommen werden nur Regeln, die einen kompletten Werbe-Host sperren, keine Regeln mit Pfaden oder
seitenbezogenen Bedingungen. Das hält Fehlblockierungen niedrig.

Mit ca. 0,9 MB ist die Liste klein genug für jede FRITZ!Box mit FRITZ!OS 8.50.

## Format

Eine Domain pro Zeile, Kommentare mit `#`. Die FRITZ!Box akzeptiert dieses Format (Wildcard-Domains),
außerdem Hosts- und Adblock-Format.

## Einrichten in der FRITZ!Box (FRITZ!OS 8.50)

Die FRITZ!Box lädt Filterlisten nur über eine **URL**, ein Datei-Upload ist nicht vorgesehen.

1. `http://fritz.box` öffnen und anmelden.
2. **Heimnetz → Netzwerk → Netzwerkeinstellungen → Erweiterte Netzwerkeinstellungen ändern**, Registerkarte **DNS-Filter**.
3. Haken bei **„DNS-Filterlisten nutzen …“** setzen.
4. **„Filterliste hinzufügen“**: Name `Nur Werbung`, URL siehe unten, **Hinzufügen**, dann **Übernehmen**.
5. Weitere vorhandene Listen (z. B. HaGeZi, OISD) entfernen, sonst wird wieder Tracking usw. gesperrt.

URL:
`https://raw.githubusercontent.com/biseinerweint1/fritzbox-werbefilter/main/fritzbox-werbung.txt`

## Wenn etwas nicht mehr geht

Im selben Reiter unter **Domain-Ausnahmen → Eigene Domain hinzufügen** die Domain als **erlaubt** eintragen.
Erlaubte Domains haben Vorrang vor der Liste. Zum schnellen Test die Filterlisten kurz ausschalten.

## Grenzen von DNS-Filtern

- Werbung, die vom selben Server wie der Inhalt kommt, lässt sich per DNS nicht filtern
  (z. B. YouTube-, Twitch-, Instagram- und viele Smart-TV-Werbungen).
- Geräte müssen die FRITZ!Box als DNS-Server nutzen. Browser mit „Sicheres DNS“ (DoH) umgehen den Filter,
  ebenso Geräte mit fest eingestelltem eigenen DNS.
- Im Betrieb als Mesh-Repeater oder IP-Client gibt es den DNS-Filter nicht.

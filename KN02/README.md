# KN02: Cloud-Onboarding & SSH

## A) Learner Lab

Lab gestartet: grüner Punkt, Budget «Used $0 of $50», Restzeit 4 Stunden. Nach 4 Stunden stoppt die
Session automatisch: EC2-Instanzen werden heruntergefahren, aber nicht gelöscht. Mit «Start Lab» wird die
Zeit wieder auf 4 Stunden gesetzt.

![Learner Lab](img/a-learner-lab.png)

EC2 in der Region us-east-1 (Nord-Virginia), Benutzername rechts oben:

![EC2](img/a-ec2.png)

## B) SSH-Schlüssel: das Zwei-Schlüssel-Experiment

### B1) Instanz `KN02`

Zwei Schlüsselpaare erstellt (`melvin1`, `melvin2`, RSA, `.pem`), für die Instanz `melvin1` gewählt.
Die beiden `.pem`-Dateien liegen in `C:\Users\jenni\.ssh\`, die Rechte sind nur für meinen Benutzer
(unter Windows mit `icacls`, wie `chmod 400` bei Linux).

![Instanz-Details](img/b1-instanz-details.png)

| | |
|---|---|
| Betriebssystem | Ubuntu 26.04.1 LTS |
| Instanztyp | t3.micro |
| CPUs | 2 vCPUs |
| RAM | 1 GiB |
| Disk | 8 GiB (gp3) |

Die Werte habe ich in der Instanz nachgeprüft: `lsb_release -d` (Ubuntu 26.04.1 LTS), `nproc` (2),
`free -h` (908 MiB, ca. 1 GiB) und beim Erstellen das Volume mit 8 GiB.

### B2) Login mit beiden Schlüsseln

**melvin1 → funktioniert:**

![Login melvin1](img/b2-login-melvin1.png)

**melvin2 → abgelehnt** (`Permission denied (publickey)`):

![Login melvin2](img/b2-login-melvin2.png)

**Public Key ↔ authorized_keys:** Oben der Public Key, den ich mit `ssh-keygen -y` aus `melvin1.pem`
extrahiert habe, unten der Inhalt von `~/.ssh/authorized_keys` auf dem Server.

![Vergleich](img/b2-vergleich.png)

Die beiden Schlüssel sind identisch. AWS hat beim Erstellen der Instanz den **öffentlichen** Schlüssel des
gewählten Schlüsselpaars (`melvin1`) in `authorized_keys` geschrieben. Beim Login prüft der Server, ob ich
den passenden **privaten** Schlüssel habe. Für `melvin2` steht kein Eintrag in `authorized_keys`, darum wird
dieser Login abgelehnt.

## C) Erste Instanz mit cloud-init & Template

### C1) cloud-init mit SSH-Schlüssel

Datei: [cloud-init-kn01.yaml](cloud-init-kn01.yaml). Das ist meine KN01-Datei, nur ergänzt um
`ssh_authorized_keys` mit dem öffentlichen Schlüssel von `melvin1` beim Benutzer `melvin`. Neue Instanz
`KN02-cloudinit` (Ubuntu 26.04, t3.micro), im GUI `melvin2` gewählt, die YAML-Datei ins Feld
«Benutzerdaten» (User data) kopiert.

![Instanz-Details C1](img/c1-instanz-details.png)

**ubuntu + melvin2 → funktioniert** (Schlüssel aus dem GUI):

![ubuntu mit melvin2](img/c1-ubuntu-melvin2.png)

**melvin + melvin1 → funktioniert** (Schlüssel aus cloud-init):

![melvin mit melvin1](img/c1-melvin-melvin1.png)

**melvin + melvin2 → abgelehnt:**

![melvin mit melvin2](img/c1-melvin-melvin2.png)

Die zwei Wege beeinflussen sich nicht: Der GUI-Schlüssel landet beim Standardbenutzer `ubuntu`, der
cloud-init-Schlüssel nur beim Benutzer `melvin`. Jeder Benutzer hat seine eigene `authorized_keys`.

### C2) Nachweise in der AWS-Instanz

Eingeloggt als `melvin` mit `melvin1`. Meine KN01-Erweiterungen sind auch in AWS da: die eigene Datei
`/etc/motd` und die Datei `bereitgestellt.txt` aus `runcmd`.

![KN01-Erweiterung](img/c2-erweiterung.png)

Der Text in der motd sagt noch «kn01v2», weil ich die KN01-Datei unverändert übernommen habe. Das zeigt,
dass es wirklich dieselbe Konfiguration ist.

cloud-init-Log, derselbe Pfad wie lokal: `/var/log/cloud-init-output.log` (braucht `sudo`, weil nur root
die Datei lesen darf):

![cloud-init-Log](img/c2-cloud-init-log.png)

### C3) Mein Template

Datei: [cloud-init-template.yaml](cloud-init-template.yaml)

| Zusätzliche Konfiguration | Wirkung |
|---|---|
| zweiter Schlüssel (Lehrperson Pangri) bei `melvin` | die Lehrperson kann sich auf meinen Instanzen anmelden |
| `ssh_pwauth: false` | kein SSH-Login mit Passwort, nur mit Schlüssel |
| `disable_root: true` | kein direkter SSH-Login als root |

Dazu `package_update: true` (beim ersten Boot `apt update`). Den Schlüssel von Pangri habe ich aus der
Datei im Modul-Repo genommen. Dort war er über mehrere Zeilen verteilt, für cloud-init muss er aber auf
**einer** Zeile stehen (`ssh-rsa <Schlüssel> pangri`).

Beide YAML-Dateien habe ich vor dem Einsatz geprüft: Python (`yaml.safe_load`) → OK und
`cloud-init schema` → «Valid schema».

### Reflexion

Ich habe meine KN01-Datei aus Multipass in AWS verwendet und nur `ssh_authorized_keys` ergänzt, weil ich
mich in AWS per SSH-Schlüssel anmelden muss. Herausgekommen ist dieselbe VM: gleicher Benutzer, gleiche
Pakete, gleiche Dateien. Die Konfiguration ist
also portabel, weil sie beschreibt, *was* auf der VM sein soll, und nicht, *wo* sie läuft. Mit Klicks im
GUI geht das nicht: Klicks werden nirgends gespeichert, man kann sie nicht kopieren, nicht versionieren und
nicht auf einer anderen Plattform wiederholen. Das ist die Idee von Infrastructure as Code: Die Datei ist
die Anleitung und gleichzeitig die Dokumentation.

# KN01: Virtualisierung & erste automatisierte VM

## A) Repository & Multipass-Test

Repo erstellt, pro KN ein Ordner, Screenshots in `img/`, Code immer als eigene Datei.

- Windows 11 Home
- Multipass 1.17.0
- Backend: virtualbox (Home hat kein Hyper-V)

Test-VM `smoke` gestartet, mit `multipass exec` geprüft und wieder gelöscht.

![Multipass-Test](img/a2-multipass-test.png)

**Bei Problemen:** Fehlertabelle A3 durchgehen (Dienst «Multipass» neu starten, halb erstellte VM mit
`multipass delete --purge <name>` löschen, `--timeout` erhöhen), sonst im Tools-Ordner unter
«Häufige Probleme» nachschauen oder den Rechner neu starten.

## B) Hypervisor-Experiment

### Vermutung

| Person | System | Backend | Vermutung |
|---|---|---|---|
| Melvin | Windows 11 Home | virtualbox | Typ 2 |
| Dzanis Tojaga | Windows 11 Enterprise | hyperv | Typ 1 |

VirtualBox ist Typ 2, weil es als normales Programm auf Windows läuft. CPU und RAM bekommt es nur
über Windows. Hyper-V ist Typ 1: Es läuft direkt auf der Hardware, und Windows selbst läuft darauf
als besondere VM.

### Mein Laptop

14 logische Prozessoren, 31,4 GB RAM (Intel Core Ultra 7 155U).

![Host-Ressourcen](img/b-host-ressourcen.png)

### Normale VM (4 CPUs, 4 GB)

`multipass launch --name test -c 4 -m 4G 26.04` → die VM sieht 4 CPUs und 3,8 GiB RAM, Swap 0B.

![lscpu und free](img/b-test-vm.png)

### 18 CPUs statt 14

Nicht abgelehnt: Die VM ist «Running», aber Ubuntu startet nie fertig. `launch` läuft in den Timeout,
`info` zeigt nur `--`, `exec` scheitert.

![CPU-Test](img/b-cpu-test.png)

### 40 GB RAM statt 31,4 GB

Zweimal derselbe Befehl, zwei Ergebnisse:

**Versuch 1:** abgelehnt, VirtualBox bricht beim Einschalten ab (kein Screenshot, nur Text):

```text
launch failed: Could not start VM: VBoxManage.exe: error: Unresolved (unknown) host platform error. (VERR_UNRESOLVED_ERROR)
```

**Versuch 2:** hat funktioniert, die VM zeigt 39 GiB. Der VirtualBox-Prozess hat sich 40,76 GB
zusichern lassen, braucht aber nur 2,53 GB echtes RAM.

![RAM-Test](img/b-ram-test.png)

### Erklärung

**CPU:** Virtuelle CPUs sind für den Host nur Threads, die sich die 14 echten Prozessoren in
Zeitscheiben teilen. Darum kann man mehr zuweisen. Beim Booten muss Ubuntu aber alle 18 vCPUs
koordinieren, und wenn ein Teil gerade keine Zeitscheibe hat, warten die anderen. Darum hängt der
Start. Mehr vCPUs als Host-Threads bringen also keine Leistung.

**RAM:** Die 40 GB sind nur versprochen, nicht belegt. Echtes RAM wird erst gebraucht, wenn die VM es
wirklich benutzt. Reicht das RAM nicht, lagert Windows auf die SSD aus (Auslagerungsdatei, wie Swap).
Bei Versuch 1 war die Auslagerungsdatei vermutlich noch zu klein, danach hat Windows sie vergrössert
(auf ca. 70 GB). Würde die VM die 39 GiB wirklich füllen, wäre der Laptop extrem langsam. In der VM
selbst gibt es keinen Swap (0B): Wird dort der RAM knapp, beendet Linux Prozesse.

**Vermutung bestätigt?** Ja. VirtualBox verhält sich wie ein normales Windows-Programm: Die vCPUs sind
Windows-Threads, und der RAM hängt davon ab, was Windows gerade hergibt. Darum hat derselbe Befehl
einmal funktioniert und einmal nicht. Das passt zu Typ 2.

**Vergleich mit der Gruppe:**

| | Melvin (VirtualBox, Typ 2) | Dzanis (Hyper-V, Typ 1) |
|---|---|---|
| Host | 14 log. Prozessoren, 31,4 GB RAM | 22 log. Prozessoren, 31,46 GiB RAM |
| Normale VM (4 CPUs, 4 GB) | 4 vCPUs in `lscpu` | 4 vCPUs in `lscpu` |
| Mehr CPUs als Host | 18 vCPUs: «Running», aber nicht erreichbar | 26 vCPUs: Start abgelehnt (Prozessor-Topologie nicht unterstützt) |
| 40 GB RAM | 1. Versuch abgelehnt, 2. Versuch 39 GiB nutzbar | Start abgelehnt (zu wenig verfügbarer Arbeitsspeicher) |

Die Backends verhalten sich unterschiedlich. Hyper-V prüft vor dem Start selbst, ob genug CPUs und RAM
da sind, und lehnt sonst ab. VirtualBox startet die VM und überlässt den Rest Windows. Darum kam meine
CPU-VM bis «Running», und mein RAM-Test hing davon ab, wie viel Auslagerungsdatei Windows gerade hatte.
Das passt zu unseren Vermutungen: Der Typ-1-Hypervisor verwaltet die Ressourcen selbst, der
Typ-2-Hypervisor ist von Windows abhängig.

Danach alle Test-VMs gelöscht: `multipass delete --purge test cpu-test ram-test`

## C1) Basis-Konfiguration

VM `kn01` mit [cloud-init-basis.yaml](cloud-init-basis.yaml) gestartet
(`--timeout 1200`, weil die Installation unter VirtualBox lange dauert).

**fastfetch und tree laufen**, ohne dass ich etwas installiert habe:

![fastfetch und tree](img/c1-fastfetch-tree.png)

**begruessung.txt:** Die ersten zwei Zeilen kommen von `write_files`, die Zeile mit dem Datum von
`runcmd`. `runcmd` läuft ganz am Schluss und hängt mit `>>` an die Datei an.

![begruessung.txt](img/c1-begruessung.png)

**cloud-init-Log:** `/var/log/cloud-init-output.log`. Hier sieht man, ob Pakete installiert wurden oder
ein Befehl fehlgeschlagen ist.

![cloud-init-Log](img/c1-cloud-init-log.png)

Die Warnungen «Error renaming ... enp0s3 to eth0» sind harmlos: cloud-init wollte die Netzwerkkarte
umbenennen, das Netzwerk funktioniert trotzdem.

Danach `kn01` gelöscht.

## C2) Eigene Konfiguration

Meine Datei (jede Zeile kommentiert): [cloud-init-kn01.yaml](cloud-init-kn01.yaml)

Dazugekommen:
- Benutzer `melvin` mit sudo ohne Passwort und Bash (`- default` bleibt als erstes Element, sonst gibt es `ubuntu` nicht mehr)
- Paket `ncdu` (nicht `htop`, das ist im Image schon drin, man könnte es also nicht nachweisen)
- Datei `/etc/motd` über `write_files`
- `runcmd` schreibt `/home/melvin/bereitgestellt.txt` mit Datum

Syntax vorher geprüft: Python (`yaml.safe_load`) → OK, `cloud-init schema` → «Valid schema».
Gestartet mit `multipass launch --name kn01v2 --cloud-init cloud-init-kn01.yaml --timeout 1200 26.04`,
danach `cloud-init status: done`.

**Benutzer:** whoami → melvin, Gruppe sudo, Shell → /bin/bash, sudo whoami → root

![Benutzer](img/c2-benutzer.png)

**Paket:** ncdu ist installiert (`ii`), im Log steht «Setting up ncdu».

![Paket](img/c2-pakete.png)

**Eigene Datei:** /etc/motd, wird beim Login angezeigt.

![Datei](img/c2-write-files.png)

**runcmd:** bereitgestellt.txt mit Datum, melvin kann sie lesen (gehört root, Rechte `-rw-r--r--`,
darum kein `chown` nötig).

![runcmd](img/c2-runcmd.png)

**Aufgefallen:** `/home/ubuntu` gehört root, weil `write_files` vor dem Anlegen der Benutzer läuft.
Lösung wäre `defer: true`, ich habe die Basis-Datei aber bewusst nicht verändert.

## D) Reflexion

| Variante | Befehle | Aktive Arbeitszeit |
|---|---|---|
| Von Hand | 8 Befehle ([d-manuell-befehle.sh](d-manuell-befehle.sh)) | 7 Min. 38 Sek. |
| Mit cloud-init | 1 Befehl | 25 Sek. |

Wartezeit der Installation nicht mitgezählt.

Von Hand vertippt man sich schnell, z. B. bei der motd oder der sudo-Regel, und man muss überall an
`sudo` denken: `echo ... > /etc/motd` geht als normaler Benutzer nicht, es braucht `sudo tee`. cloud-init
läuft dagegen als root und jedes Mal gleich. Für 10 VMs bräuchte ich von Hand über 75 Minuten, mit
cloud-init ist es zehnmal derselbe Befehl. Die YAML-Datei dokumentiert ausserdem genau, wie die VM
eingerichtet ist, und liegt versioniert in Git. Die Grenze: cloud-init läuft nur beim ersten Boot,
Änderungen wirken nur auf neue VMs. Für spätere Änderungen an laufenden Servern braucht es z. B. Ansible.

Am Schluss alle KN01-VMs gelöscht, `multipass list` zeigt «No instances found».

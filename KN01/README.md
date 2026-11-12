# KN01: Virtualisierung & erste automatisierte VM

## A) Repository & Multipass-Test

### Umgebung

| | |
|---|---|
| Betriebssystem / Edition | _TODO (z. B. Windows 11 Pro)_ |
| Multipass-Version | _TODO_ |
| Backend (`local.driver`) | _TODO (z. B. hyperv)_ |

### Test-VM `smoke`

![Multipass-Test](img/a2-multipass-test.png)

_Screenshot mit: `multipass version`, `multipass get local.driver`, `multipass list` (smoke = Running), `multipass exec smoke -- lsb_release -a`, Windows-Edition._

<!-- Falls Multipass nicht lief: Fehlermeldung (Screenshot) + welche Loesungen aus A3 versucht wurden -->

## B) Hypervisor-Experiment

**Gruppe:** _TODO (Namen)_

### Backends und Vermutung

| Mitglied | OS | Backend | Vermutung Typ | Begruendung |
|---|---|---|---|---|
| Melvin | _TODO_ | _TODO_ | _TODO_ | _TODO_ |
| _TODO_ | | | | |

### Host-Ressourcen

![Host-Ressourcen](img/b-host-ressourcen.png)

Logische Prozessoren: _TODO_ · RAM: _TODO_

### Overcommitment CPU

`multipass launch --name cpu-test -c <Host-CPUs + 4>` → `lscpu | grep "CPU(s)"`

![CPU-Test](img/b-cpu-test.png)

### Overcommitment RAM

`multipass launch --name ram-test -m <Host-RAM + 8>G` → `free -h`

![RAM-Test](img/b-ram-test.png)

### Erklaerung

_TODO – mit Zeitscheiben/Threads (CPU) und Swap (RAM) begruenden, warum mehr zugewiesen werden kann (oder nicht). Vermutung bestaetigt? Unterschiede zwischen den Backends der Gruppe?_

## C) Erste automatisierte VM mit cloud-init

### C1) Basis-Konfiguration

Datei: [cloud-init-basis.yaml](cloud-init-basis.yaml)

![neofetch und tree](img/c1-neofetch-tree.png)

![begruessung.txt](img/c1-begruessung.png)

**Herkunft der Zeilen in `begruessung.txt`:** _TODO – welcher Teil aus `write_files`, welcher aus `runcmd`._

![cloud-init-Log](img/c1-log.png)

Log-Pfad fuer die Fehlersuche: `/var/log/cloud-init-output.log`

### C2) Eigene Konfiguration

Datei: [cloud-init-kn01.yaml](cloud-init-kn01.yaml) (jede Zeile kommentiert, vorher mit yamllint.com geprueft)

```bash
multipass launch --name kn01v2 --cloud-init cloud-init-kn01.yaml 26.04
```

| Erweiterung | Nachweis |
|---|---|
| Benutzer `melvin` (sudo, bash) | `sudo su - melvin`, `id`, `echo $SHELL` → ![](img/c2-user.png) |
| Paket `htop` | `htop --version` → ![](img/c2-paket.png) |
| Datei `/etc/motd` | Login-Banner bzw. `cat /etc/motd` → ![](img/c2-motd.png) |
| runcmd-Befehl | `cat /home/melvin/erstellt.txt` → ![](img/c2-runcmd.png) |

## D) Reflexion: von Hand vs. automatisiert

| Variante | aktive Arbeitszeit |
|---|---|
| Von Hand (`manuell`) | _TODO_ |
| Automatisiert (ein Befehl) | _TODO_ |

_TODO – 5–8 Saetze: Fehler bei Handarbeit, die cloud-init ausschliesst · 10 VMs morgen? · Grenzen von cloud-init (laeuft nur beim ersten Boot, …)._

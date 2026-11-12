# KN01: Virtualisierung & erste automatisierte VM

## A) Repository & Multipass-Test

### Umgebung

| | |
|---|---|
| Betriebssystem / Edition | Windows 11 Home |
| Multipass-Version | 1.17.0 |
| Backend (`local.driver`) | virtualbox |

Da Windows 11 Home kein Hyper-V enthält, läuft Multipass mit VirtualBox als Backend.
Multipass 1.17 zeigt bei jedem Befehl eine Warnung, dass der VirtualBox-Treiber veraltet ist
und künftig durch den HCS-Treiber (Host Compute System) ersetzt wird. Für dieses Modul
funktioniert VirtualBox weiterhin; Multipass wird während des Moduls nicht aktualisiert.

### Test-VM `smoke`

![Multipass-Test](img/a2-multipass-test.png)

Die Test-VM `smoke` (1 CPU, 1 GB RAM, 5 GB Disk, Ubuntu 26.04) wurde erfolgreich gestartet
(Status «Running»). Mit `multipass exec` wurde ein Befehl in der VM ausgeführt, ohne sich
einzuloggen. Die IPv4-Adresse wird als `--` angezeigt, weil die VM bei VirtualBox hinter NAT läuft.
Danach wurde die VM mit `multipass delete --purge smoke` wieder gelöscht.
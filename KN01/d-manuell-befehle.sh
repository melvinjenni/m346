#!/bin/bash
# KN01 Teil D: Zustand von cloud-init-kn01.yaml von Hand herstellen (nicht mehr, nicht weniger)
# Auf dem Host:  multipass launch --name manuell 26.04
# Dann:          multipass shell manuell
# Jetzt Stoppuhr starten und die Befehle einzeln eintippen.

# 1) package_update + packages: Paketlisten aktualisieren, drei Pakete installieren
sudo apt update
sudo apt install -y fastfetch tree ncdu

# 2) users: Benutzer melvin mit Home, Bash und Gruppe sudo anlegen
sudo useradd -m -s /bin/bash -G sudo melvin
# sudo ohne Passwort für melvin erlauben
echo 'melvin ALL=(ALL) NOPASSWD:ALL' | sudo tee /etc/sudoers.d/90-melvin

# 3) write_files: begruessung.txt (Basis) und eigene /etc/motd anlegen
printf 'Diese Datei wurde von cloud-init erstellt.\nNiemand hat sie von Hand angelegt.\n' | sudo tee /home/ubuntu/begruessung.txt
printf 'Willkommen auf kn01v2 - eingerichtet mit cloud-init.\nVerantwortlich: Melvin Jenni\n' | sudo tee /etc/motd

# 4) runcmd: Datum an begruessung.txt anhängen (Basis) und eigene Datei bei melvin anlegen
echo "Installation abgeschlossen am $(date)" | sudo tee -a /home/ubuntu/begruessung.txt
echo "Bereitgestellt am $(date)" | sudo tee /home/melvin/bereitgestellt.txt

# Stoppuhr anhalten. Kurzer Kontrollblick:
id melvin; cat /etc/motd /home/ubuntu/begruessung.txt

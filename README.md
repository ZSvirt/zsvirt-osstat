# zsvirt-osstat

English · [简体中文](README.zh.md)

A Linux host statistics recorder for investigating incidents after they happen. `zsvirt-osstat.service` writes time-stamped samples of CPU, memory, disk I/O, interrupts and processes to local files. If a host slowed down at 14:05, you can inspect the archive covering that interval alongside the system journal.

## Build and start on EL8

The repository and RPM are named `zsvirt-osstat`. The installed executable is `/usr/bin/getosstat` and the systemd unit is `zsvirt-osstat.service`.

If upgrading from a package that used the old `getosstat` unit, stop and disable that unit before installing the new RPM. Only one collector should write to the statistics directory.

Run these commands from the repository root on an Enterprise Linux 8 host with systemd. Build as a regular user. The RPM declares the runtime dependencies, including `sysstat` and `procps-ng`.

```bash
sudo dnf install -y rpm-build tar gzip
bash build-el8.sh
sudo dnf install ./rpmbuild/RPMS/noarch/zsvirt-osstat-1.0.0-2.el8.noarch.rpm
sudo systemctl enable --now zsvirt-osstat.service
sudo systemctl is-active zsvirt-osstat.service
```

The source RPM is in `rpmbuild/SRPMS/`. To build elsewhere, set `RPMBUILD_TOPDIR` to an absolute directory before running the script.

## Find samples

```bash
sudo ls -lt /var/log/zsvirt-getosstat/
sudo tail -n 20 /var/log/zsvirt-getosstat/meminfo.txt
sudo journalctl -u zsvirt-osstat.service -n 30 --no-pager
```

Collectors start at different times. Allow a full sampling interval for the file you want. If a file is missing, check the collector switch and the service journal.

Active files have names such as `meminfo.txt` and `iostat.txt`. Around each quarter hour, the service moves them into a directory named `statisticsYYYYMMDDhhmmsslog` and creates a matching `.tar.gz` archive containing `.txt.bz2` files. The timestamp records rotation time. For a 14:05 incident, start with the archive created around 14:15 and check timestamps inside.

## Configure collection

Edit `/etc/sysconfig/getosstat` and run `sudo systemctl restart zsvirt-osstat.service`. The [sample configuration](conf/getosstat) lists every switch and period. For example, set `VMSTAT="ON"` and `VMSTAT_PERIOD=60` to collect virtual memory statistics.

| Enabled by default | Interval in seconds |
| --- | ---: |
| Memory information and top | 60 |
| sar | 63 |
| iostat | 67 |
| pidstat | 73 |
| Interrupts and mpstat | 300 |
| Process and thread list | 900 |

- `STAT_DIR` defaults to `/var/log/zsvirt-getosstat`. Use a dedicated directory. Rotation moves **all** top-level `*.txt` files.
- `BACKUP_RETENTION_DAYS` defaults to 7. Cleanup uses the modification time of top-level `statistics*log` directories. The service can rotate early when it detects 2 MiB of active data. There is no hard cap on disk usage.
- `sudo systemctl disable --now zsvirt-osstat.service` stops collection and disables startup at boot.

## Protect host data

The service runs as root. Only trusted administrators should be able to edit the configuration or files in `/opt/osstat/externstat/`, which the service runs with `sh`. Process samples can contain full command lines and credentials. Review and redact samples before sharing them.

## License

[Apache License 2.0](LICENSE).

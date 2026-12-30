# zsvirt-osstat

[English](README.md) · 简体中文

在 Linux 宿主机上持续记录 CPU、内存、磁盘 I/O、中断和进程数据。遇到短时卡顿，可以按时间找到事发时的采样文件，和系统日志一起排查。

## 在 EL8 上安装

仓库和 RPM 均名为 `zsvirt-osstat`。安装后的可执行文件为 `/usr/bin/getosstat`，systemd 服务名为 `zsvirt-osstat.service`。

若从使用旧服务名 `getosstat` 的版本升级，请在安装新 RPM 前停用旧服务并取消其开机启动，避免两个采集进程同时写入。

在使用 systemd 的 Enterprise Linux 8 主机上，进入仓库根目录。普通用户即可构建 RPM，安装时由 DNF 解析 `sysstat`、`procps-ng` 等运行依赖。

```bash
sudo dnf install -y rpm-build tar gzip
bash build-el8.sh
sudo dnf install ./rpmbuild/RPMS/noarch/zsvirt-osstat-1.0.0-2.el8.noarch.rpm
sudo systemctl enable --now zsvirt-osstat.service
sudo systemctl is-active zsvirt-osstat.service
```

源码 RPM 位于 `rpmbuild/SRPMS/`。需要更换构建目录时，运行脚本前将 `RPMBUILD_TOPDIR` 设为绝对路径。

## 查找故障时段的采样

```bash
sudo ls -lt /var/log/zsvirt-getosstat/
sudo tail -n 20 /var/log/zsvirt-getosstat/meminfo.txt
sudo journalctl -u zsvirt-osstat.service -n 30 --no-pager
```

各采集项错峰启动。首次运行时，先等待对应的采样周期。如果仍没有文件，请检查采集开关和服务日志。

当前数据保存在 `meminfo.txt`、`iostat.txt` 等文件中。服务通常每刻钟归档一次，目录名为 `statisticsYYYYMMDDhhmmsslog`，其中同名的 `.tar.gz` 包含各项 `.txt.bz2` 文件。目录时间表示归档时刻。例如，排查 14:05 的卡顿，可以先找 14:15 左右生成的归档，再核对文件内的采样时间。

## 调整采集项

编辑 `/etc/sysconfig/getosstat`，然后执行 `sudo systemctl restart zsvirt-osstat.service`。所有开关和周期见[默认配置](conf/getosstat)。例如，将 `VMSTAT="ON"` 和 `VMSTAT_PERIOD=60` 写入对应配置项，可每分钟采集一次虚拟内存统计。

| 默认开启的采集项 | 周期（秒） |
| --- | ---: |
| 内存信息、top | 60 |
| sar | 63 |
| iostat | 67 |
| pidstat | 73 |
| 中断、mpstat | 300 |
| 进程和线程列表 | 900 |

- `STAT_DIR` 默认为 `/var/log/zsvirt-getosstat`。请使用专用目录，归档时会移动该目录下的**所有 `*.txt` 文件**。
- `BACKUP_RETENTION_DAYS` 默认为 7。服务按顶层 `statistics*log` 目录的修改时间清理过期备份。检测到活动数据达到 2 MiB 时可提前归档。保留天数不限制磁盘总用量。
- 停止采集并取消开机启动可执行 `sudo systemctl disable --now zsvirt-osstat.service`。

## 保护主机数据

服务以 root 身份运行，会加载配置文件并用 `sh` 执行 `/opt/osstat/externstat/` 下的普通文件。请仅允许受信任的管理员写入这些位置。进程采样可能包含完整命令行和凭据，对外分享前请先脱敏。

## 许可证

[Apache License 2.0](LICENSE)。

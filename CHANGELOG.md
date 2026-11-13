# Changelog — android_device_samsung_mt6768-common (M32)

Alle bemerkenswerten Änderungen dieses Repos.
Format angelehnt an [Keep a Changelog](https://keepachangelog.com/); Versionslogik
folgt dem ROM-Release (LineageOS 24.0 / Android 17).

## [Unreleased]

### Added
- SELinux-Service-Typ/-Contexts für Samsung `ISehHyPer`, Lineage Touch-HAL,
  Lineage LiveDisplay (qcom-Variante) und NXP NFC — die Daemons liefen unter
  Enforcing ungelabelt in der `init`-Domain.
- `sysfs_camera`-Typ + Labels für Kamera-Flash-/Sensor-Knoten,
  `genfscon`-Einträge für Thermistoren, Ladung, Wakeup-Quellen, mdnie
  (Display) und TSP (Touch).
- JPEG-Bridge-Zugriff (`/proc/mtk_jpeg`, `JPG_BRIDGE_ENC_IO_*`) für den
  Kamera-HAL.
- `init.target.rc`: Perf-Nodes des Power-HALs (perfmgr/stune/ged/mali/cpufreq)
  werden per `chmod 0666` beschreibbar gemacht (DAC-Restriktion umgangen, da
  `dac_override` neverallow-gesperrt ist).

### Fixed
- **SIM-Erkennung tot / Phone-Startup-ANR:** `secril_config_svc SimConfig` (liest
  `/mnt/vendor/efs/factory.prop` und setzt `ro.vendor.multisim.simslotcount`) lief blind,
  weil das generische `efs_file`-Label für `/mnt/vendor/efs` fehlte und der Dienst
  `mnt_vendor_file:file` nicht lesen darf → `simslotcount=1`, `IRadio/slot2` wurde nie
  registriert, das DSDS-Framework wartete in `IRadio.getService()` endlos. Fix:
  EFS-Label wiederhergestellt + Erste-Boot-Bridge (`mnt_vendor_file:file` read, da
  SimConfig vor der `restorecon_recursive` läuft). Belegt: factory.prop sagt
  `simslotcount=2`/`dsds`.
- **Kamera-Crash unter Enforcing (SIGSEGV in `PipelineModelSessionBasic`):**
  `IMtkPower::getService()` lieferte `nullptr` (stille `dontaudit`-Denial auf
  `hal_power_hwservice`), der HAL dereferenzierte ohne Null-Check. Gelöst über
  `hal_client_domain(hal_camera_default, hal_power)` (neverallow-konform,
  Muster der MTK-Referenz) plus Entfernen der `dontaudit`-Regeln.
- Power-HAL-Sysfs-Schreibzugriffe (`dac_override`-Spam, tote Boost-Nodes).
- Suspend-/Sensoren-/Thermal-/NFC-Denials aus der Phase-1-AVC-Inventur.
- Soong-Namespace-Import zeigte auf `vendor/samsung/a32` (existiert auf dem
  M32-Tree nicht) → `vendor/samsung/m32`.

### Changed
- SELinux ist jetzt dauerhaft **Enforcing** (`androidboot.selinux=permissive`
  aus der Kernel-Cmdline entfernt); tote Build-Flag
  `BOARD_MTK_SEPOLICY_IS_LEGACY` entfernt.

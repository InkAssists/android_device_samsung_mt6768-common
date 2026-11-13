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
- **Deutlich besserer Energieverbrauch** (Standby + aktive Nutzung) gegenüber den
  früheren 24.0-Builds. Zwei belegte Beiträge: (1) die Power-HAL-Perf-Nodes sind per
  `chmod 0666` direkt beschreibbar — vorher scheiterte jeder Schreibevent am
  DAC-Check und musste über `CAP_DAC_OVERRIDE` ausweichen, was 24/7 Audit-Spam
  (logd-Dauerschreiberei, CPU-Wachphasen) produzierte; heute 0 Denials unter Last.
  (2) `vendor.samsung.hardware.hyper` registriert seinen Service sauber
  (`add_service` + `service_contexts`) statt im Crash-Loop zu hängen (30 Tombstones
  am 12.11.). Hinweis zur Einordnung: frühe Messungen liefen zeitweise ohne
  eingelegte SIM bzw. mit defektem Telefonie-Stack — ohne Mobilfunk ist jedes
  Gerät sparsamer; die belastbare Standby-Zahl kommt aus Messungen mit aktivem
  DSDS-Betrieb.
- SELinux ist jetzt dauerhaft **Enforcing** (`androidboot.selinux=permissive`
  aus der Kernel-Cmdline entfernt); tote Build-Flag
  `BOARD_MTK_SEPOLICY_IS_LEGACY` entfernt.

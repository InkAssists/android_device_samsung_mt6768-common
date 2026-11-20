# SKU-Kennung fuer die gemeinsamen Trees.
#
# Hintergrund: Bei den beiden M32-SKUs ist PRODUCT_DEVICE (= TARGET_DEVICE)
# identisch "m32", weil das die Kennung ist, die die Geräte selbst melden.
# SKU-Gates duerfen deshalb NICHT ueber TARGET_DEVICE laufen, sondern ueber
# TARGET_SAMSUNG_SKU aus dem Produkt-Makefile (lineage_m32dd.mk).
#
# Aufloesung in dieser Reihenfolge:
#   1. TARGET_SAMSUNG_SKU  - explizit gesetzt im Produkt-Makefile (SKU-Builds)
#   2. TARGET_DEVICE       - bereits gesetzt in BoardConfig-Kontext
#   3. TARGET_PRODUCT ohne "lineage_"-Praefix - Produkt-Kontext, wo
#      TARGET_DEVICE noch nicht existiert (product_config laeuft vor
#      board_config). Dadurch bleibt DEVICE_SKU == TARGET_DEVICE fuer alle
#      bestehenden Produkte (m32, a32, f22, ...) und ihr Verhalten identisch.
DEVICE_SKU := $(if $(TARGET_SAMSUNG_SKU),$(TARGET_SAMSUNG_SKU),$(if $(TARGET_DEVICE),$(TARGET_DEVICE),$(patsubst lineage_%,%,$(TARGET_PRODUCT))))

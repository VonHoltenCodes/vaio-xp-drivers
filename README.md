# Sony VAIO Windows XP Drivers (SiS 65x chipset era)

Working, patched XP drivers for early-2000s Sony VAIO desktops built on SiS
chipsets — recovered, diagnosed, and fixed on a **PCV-RX860(UC)** (SiS 651 +
SiS 962, Socket 478) in July 2026. Sony pulled all support downloads for these
machines years ago, and the generic driver packages floating around don't
match Sony's PCI subsystem IDs out of the box. These do.

## The machine that started this

| Device | Hardware ID | Driver |
|--------|-------------|--------|
| Onboard audio | `PCI\VEN_1039&DEV_7012&SUBSYS_8127104D` | `SiS7012_Audio/` |
| 56k soft modem | `PCI\VEN_1039&DEV_7013&SUBSYS_8128104D` | `SiS7013_Modem_Agere/` |

`104D` = Sony's PCI vendor ID; other `SUBSYS_xxxx104D` VAIOs of this era are
likely the same silicon and should work with the same patch approach.

## What's in here

### `SiS7012_Audio/`
SiS 7012 AC'97 audio driver v5.00.00.6033 (Jan 2002), from the official SiS
package ([Internet Archive](https://archive.org/details/sis-7012-pci-audio-chipset-windows-driver-package)).
On the RX860 the codec behind the 7012 controller is a Yamaha YMF753; the
generic SiS driver handles it fine.

**Patch applied:** the stock `SIS7012.INF` only matched specific OEM subsystem
IDs (ASUS/ECS/NEC/...) — Sony's wasn't listed, so installs failed with Setup
API error `0xE0000203` / `-536870397` ("no driver selected"). Added the Sony
ID and re-enabled the generic `VEN_1039&DEV_7012` match. Unpatched original
kept as `SIS7012.ORIG`.

### `SiS7013_Modem_Agere/`
Agere Systems AC'97 Modem driver v2.1.36 (Nov 2003, `AGRSM.sys`), from the
DriverPacks.net modem pack ([Internet Archive](https://archive.org/details/driver-packs-xp)).

**Why Agere:** the SiS 7013 is only the AC-link controller — the driver must
match the codec chip on the modem riser. Sony's archived support page for the
RX860 lists the original driver as "Lucent Soft Modem Driver" (Lucent = Agere).
The PCTel HSP56 driver (the usual suggestion for SiS 7013) binds but fails
with **Code 10** on these Sonys. Patch applied: added Sony's subsystem ID to
the INF models list (original kept as `AGRMDwxp.ORIG`).

### `tools/AUDIO_ID_CHECK.vbs`
Zero-install hardware inventory for the target XP machine. Double-click it on
the vintage box; it uses built-in WMI and writes `IDS_RESULT.TXT` next to
itself (run it from a USB stick) listing all audio/multimedia devices, all
problem devices with error codes, every PCI hardware ID, and the system model.
Run this FIRST on any new build — it turns driver guessing into a lookup.

## Install procedure (both drivers)

Don't use any bundled `SETUP.EXE` — install through Device Manager so the
INF match is transparent:

1. Device Manager → right-click the yellow-`?` device → **Update Driver**
2. "No, not this time" → **Install from a list or specific location**
3. Check only *Include this location in the search* → browse to the driver folder
4. The INF edits break the `.cat` signatures, so XP warns the driver is not
   digitally signed → **Continue Anyway**
5. Reboot. Verify the modem via Control Panel → Phone and Modem Options →
   Modems → Properties → Diagnostics → **Query Modem** (expect ATI responses).

If a previous wrong driver is bound (e.g. "HSP56 MR"), uninstall it in Device
Manager and *Scan for hardware changes* before installing the right one.

## Adapting to another VAIO

1. Run `tools/AUDIO_ID_CHECK.vbs`, read `IDS_RESULT.TXT`
2. If the `SUBSYS` differs from the IDs above, add a model line for it in the
   relevant INF (copy an existing line, swap the ID — see the `.ORIG` diffs
   for exactly what was changed)
3. Same Device Manager procedure

## Sources & credits

- SiS 7012 audio package: [archive.org/details/sis-7012-pci-audio-chipset-windows-driver-package](https://archive.org/details/sis-7012-pci-audio-chipset-windows-driver-package)
- Agere modem driver: DriverPacks.net modem pack via [archive.org/details/driver-packs-xp](https://archive.org/details/driver-packs-xp)
- Codec identification: Sony eSupport original-drivers list for PCV-RX860
  (Wayback Machine, 2007 snapshot) — "Yamaha YMF753 Audio" / "Lucent Soft Modem"
- Drivers are the property of their respective (mostly defunct) vendors;
  redistributed here for hardware preservation.

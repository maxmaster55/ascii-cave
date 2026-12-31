# What this computer has, one fact a line, for services/Machine.qml. Reads names only and wakes nothing.
for tool in tailscale pixelscale open-quickshare nh nixos-rebuild; do
  if command -v "$tool" >/dev/null; then echo "tool $tool"; fi
done

for light in /sys/class/backlight/*/; do
  if [ -e "$light" ]; then echo "backlight $light"; break; fi
done

# The processor's temperature: Intel's zone, else the sensor of AMD, Intel or ARM
for zone in /sys/class/thermal/thermal_zone*; do
  if [ "$(cat "$zone/type" 2>/dev/null)" = x86_pkg_temp ]; then echo "sensor $zone/temp"; found=1; break; fi
done
if [ -z "${found:-}" ]; then
  for sensor in /sys/class/hwmon/hwmon*; do
    case $(cat "$sensor/name" 2>/dev/null) in
      k10temp | zenpower | coretemp | cpu_thermal) echo "sensor $sensor/temp1_input"; break ;;
    esac
  done
fi

# The slot an NVIDIA card sits in: asking the slot, and not the card, never wakes the card. Set CAVE_CARD_SLOT
# (for example 0000:00:01.0) when the card may be missing from the system at login.
slot=${CAVE_CARD_SLOT:+/sys/bus/pci/devices/$CAVE_CARD_SLOT}
if [ -z "$slot" ]; then
  for card in /sys/bus/pci/devices/*; do
    case $(cat "$card/vendor" "$card/class" 2>/dev/null | tr '\n' ' ') in
      "0x10de 0x03"*) slot=$(dirname "$(readlink -f "$card")"); break ;;
    esac
  done
fi
if [ -e "$slot/power_state" ]; then echo "slot $slot/power_state"; fi

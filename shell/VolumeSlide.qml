// The volume. Moving it also ends a mute.
import QtQuick
import qs.services

Slide {
    name: "volume"
    pic: Sound.muted || !Sound.volume ? "muted" : "volume"
    level: Sound.volume < 45 ? 1 : 2
    value: Sound.volume
    onMoved: v => {
        if (Sound.muted) Sound.setMuted(false);
        Sound.setVolume(v);
    }
}

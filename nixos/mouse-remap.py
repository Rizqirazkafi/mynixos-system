import sys
import struct

EVENT_FORMAT = 'llHHi'
EVENT_SIZE = struct.calcsize(EVENT_FORMAT)

EV_KEY = 1
BTN_SIDE = 275   # Back button
BTN_EXTRA = 276  # Front button

KEY_PAGEUP = 104
KEY_PAGEDOWN = 109

while True:
    data = sys.stdin.buffer.read(EVENT_SIZE)
    if not data:
        break

    sec, usec, type_, code, value = struct.unpack(EVENT_FORMAT, data)

    if type_ == EV_KEY:
        if code == BTN_EXTRA:    # 276 (Front) -> Page Up
            code = KEY_PAGEUP
        elif code == BTN_SIDE:   # 275 (Back) -> Page Down
            code = KEY_PAGEDOWN

    sys.stdout.buffer.write(struct.pack(EVENT_FORMAT, sec, usec, type_, code, value))
    sys.stdout.buffer.flush()

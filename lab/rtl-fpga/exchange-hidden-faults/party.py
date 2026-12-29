"""Everybody but the real FPGA: the fakes (0-7) and the host (8), all with the same few lines, written again from the contract (SCAMBIO.md §2-5). They tell the truth unless a drill says otherwise."""
import struct
from collections import deque

import numpy as np

from board import HOST

MASK = 0xFFFFFF
HEADER = struct.Struct('<HHIHHIBBHI8x32s')                              # magic, session, position|sender, lot, run, k, lines, credits, 0, crc, 0, 16 credits


class Message:
    def __init__(self, lot, run, k, lines, credits, data):
        self.lot, self.run, self.k, self.lines, self.credits, self.data = lot, run, k, lines, credits, data


class Broken(Exception):
    """what the real one has written is against the contract"""


class Party:
    def __init__(self, board, me):
        self.b, self.me, self.size = board, me, 1 << board.a
        r, a = board.real, board.a
        ring = 64 << a
        there, here = (r if me == HOST else me), r                      # my place in the page of the real one; its place in mine
        self.out = board.pages[r][there * ring:(there + 1) * ring].reshape(-1, 64)
        self.inn = board.pages[me][here * ring:(here + 1) * ring].reshape(-1, 64)
        self.bell_out = board.pages[r][8 * ring + 8 * there:][:8].view(np.uint64)
        self.bell_in = board.pages[me][8 * ring + 8 * here:][:8].view(np.uint64)
        self.start()

    def start(self):
        self.session = self.b.session
        self.tail = self.freed = self.head = self.told = self.seen = 0
        self.cap = None                                                 # reads, but says so only up to this position
        self.deaf = False                                               # does not read
        self.owed, self.got = deque(), deque()                          # credits to give back; credits received
        self.rereads = self.sent = self.received = 0

    # ---------------------------------------------------------------- bells
    def ring(self, tail=None, head=None, session=None):
        tail, session = self.tail if tail is None else tail, self.session if session is None else session
        if head is None:
            head = self.head if self.cap is None else max(self.told, min(self.head, self.cap))
            self.told = head
        self.bell_out[0] = (tail & MASK) | (head & MASK) << 24 | session << 48

    def look(self):
        v = int(self.bell_in[0])
        if v >> 48 != self.session:
            return
        tail, head = v & MASK, v >> 24 & MASK
        if 0 < (tail - self.seen) & MASK < 1 << 23:
            if (tail - self.head) & MASK > self.size:
                raise Broken(f'for {self.me}: a bell with a tail {(tail - self.head) & MASK} lines ahead, the ring has {self.size}')
            self.seen = tail
        if 0 < (head - self.freed) & MASK < 1 << 23:
            if (head - self.freed) & MASK > (self.tail - self.freed) & MASK:
                raise Broken(f'for {self.me}: a bell with an impossible head')
            self.freed = head

    # ---------------------------------------------------------------- sending
    room = property(lambda self: self.size - ((self.tail - self.freed) & MASK))

    def message(self, lot, run, k, words, credits=(), pos=None, magic=0x5846, session=None, sender=None, lines=None, count=None):
        data = np.zeros(0, np.uint8) if words is None else np.ascontiguousarray(words, np.uint16).view(np.uint8)
        n = (len(data) + 63) // 64
        body = np.full(n * 64, 0xAD, np.uint8)
        body[:len(data)] = data
        pos, sender = self.tail if pos is None else pos, (255 if self.me == HOST else self.me) if sender is None else sender
        cr = struct.pack(f'<{len(credits[:16])}H', *credits[:16]).ljust(32, b'\0')
        fields = [magic, self.session if session is None else session, (pos & MASK) | sender << 24, lot, run, k & 0xFFFFFFFF, n if lines is None else lines, len(credits) if count is None else count, 0]
        head = HEADER.pack(*fields, 0, cr)
        crc = ~self.b.crc(self.b.crc(0xFFFFFFFF, body), head) & 0xFFFFFFFF
        return np.concatenate([np.frombuffer(HEADER.pack(*fields, crc, cr), np.uint8), body]).reshape(-1, 64)

    def write(self, lines, pos=None):
        pos = self.tail if pos is None else pos
        for i in range(len(lines) - 1, -1, -1):
            self.out[(pos + i) & (self.size - 1)] = lines[i]

    def send(self, lot, run, k, words, credits=None):
        """a good message, if there is room, with the credits I owe"""
        self.look()
        n = 0 if words is None else (len(words) + 31) // 32
        if self.room < 1 + n:
            return False
        if credits is None:
            credits = [self.owed.popleft() for _ in range(min(16, len(self.owed)))]
        self.write(self.message(lot, run, k, words, credits))
        self.tail = (self.tail + 1 + n) & MASK
        self.sent += 1
        self.ring()
        return True

    def flush(self):
        while self.owed and self.send(0, 0, 0, None):
            pass
        self.ring()

    # ---------------------------------------------------------------- receiving
    def read(self):
        """the good messages that are there"""
        out = []
        if self.deaf:
            return out
        self.look()
        while self.seen != self.head:
            raw = self.inn[self.head & (self.size - 1)].tobytes()
            magic, session, place, lot, run, k, lines, n, zero, crc, cr = HEADER.unpack(raw)
            waiting = (self.seen - self.head) & MASK
            good = magic == 0x5846 and session == self.session and place == (self.head | self.b.real << 24) and n <= 16 and 1 + lines <= waiting
            if good:
                at = [(self.head + 1 + i) & (self.size - 1) for i in range(lines)]
                body = self.inn[at].tobytes() if lines else b''
                good = ~self.b.crc(self.b.crc(0xFFFFFFFF, body), raw[:20] + b'\0\0\0\0' + raw[24:]) & 0xFFFFFFFF == crc
            if not good:
                self.rereads += 1
                return out
            self.head = (self.head + 1 + lines) & MASK
            self.received += 1
            credits = struct.unpack('<16H', cr)[:n]
            self.got.extend(credits)
            if self.cap is None and (self.head - self.told) & MASK >= self.size // 4:
                self.ring()
            out.append(Message(lot, run, k, lines, credits, np.frombuffer(body, np.uint16)))
        return out

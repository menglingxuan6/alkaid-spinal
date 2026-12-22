"""独立生成 8b/10b 参考表，并用 Python 标准库交叉检查整帧和 CRC。"""
from binascii import crc_hqx
from pathlib import Path
from random import Random

# IEEE 802.3 Clause 36 数据码表，字符串左端先发送。
NEGATIVE_6 = """
100111 011101 101101 110001 110101 101001 011001 111000
111001 100101 010101 110100 001101 101100 011100 010111
011011 100011 010011 110010 001011 101010 011010 111010
110011 100110 010110 110110 001110 101110 011110 101011
""".split()
POSITIVE_6 = """
011000 100010 010010 110001 001010 101001 011001 000111
000110 100101 010101 110100 001101 101100 011100 101000
100100 100011 010011 110010 001011 101010 011010 000101
001100 100110 010110 001001 001110 010001 100001 010100
""".split()
FOUR = [
    "1011 1001 0101 1100 1101 1010 0110 1110".split(),
    "0100 1001 0101 0011 0010 1010 0110 0001".split(),
]


def encode(byte, rd):
    y, x = divmod(byte, 32)
    front = (NEGATIVE_6, POSITIVE_6)[rd][x]
    mid = rd + front.count("1") - 3
    tail = FOUR[mid][y]
    # A7 的六个例外，按 6 位码的具体取值判别。
    if y == 7:
        if not mid and front in ("100011", "010011", "001011"):
            tail = "0111"
        if mid and front in ("110100", "101100", "011100"):
            tail = "1000"
    symbol = front + tail
    return int(symbol, 2), rd + symbol.count("1") - 5


def frame(samples):
    payload = b"".join(sample.to_bytes(2, "big") for sample in samples)
    body = bytes.fromhex("BC BC") + payload + bytes.fromhex("3C 3C")
    assert len(body) == 244
    return body + crc_hqx(body, 0xFFFF).to_bytes(2, "big")


def stream_vectors(build):
    """激励按组存放，参考帧按通道展开，帧间成对空闲码保持 RD。"""
    rng = Random(0xA11D)
    rd = 0
    with (build / "adc.hex").open("w") as adc, (build / "stream.hex").open("w") as output:
        for _ in range(256):
            raw = [rng.randrange(4096) for _ in range(120)]
            adc.writelines(f"{v:03X}\n" for v in raw)
            samples = [(raw[12*g + ch] << 4) | ((ch % 2) << 3)
                       for ch in range(12) for g in range(10)]
            for byte in frame(samples):
                symbol, rd = encode(byte, rd)
                output.write(f"{(rd << 10) | symbol:03X}\n")


def main():
    build = Path("build")
    build.mkdir(exist_ok=True)
    # 每个表项高一位是编码后的 RD，低十位是期望符号。
    codes = []
    for rd in (0, 1):
        for byte in range(256):
            symbol, following = encode(byte, rd)
            assert following in (0, 1)
            codes.append(f"{(following << 10) | symbol:03X}\n")
    (build / "codes.hex").write_text("".join(codes))

    # 保留原始黄金向量，验证其与独立模型一致。
    golden = Path("sim/expected_frame_symbols.hex").read_text()
    expected = [int(s, 16) for line in golden.splitlines() for s in line.split("//")[0].split()]
    samples = [((512 + 12*g + ch) << 4) | (((ch + g) % 2) << 3)
               for ch in range(12) for g in range(10)]
    rd = 0
    packet = frame(samples)
    assert len(expected) == len(packet)
    for i, byte in enumerate(packet):
        symbol, rd = encode(byte, rd)
        assert expected[i] == symbol, f"golden index {i}: {expected[i]:03X} != {symbol:03X}"
    assert rd == 1
    assert crc_hqx(b"123456789", 0xFFFF) == 0x29B1
    assert frame([0]*120)[-2:] == bytes.fromhex("9E 45")
    assert frame(range(0xA000, 0xA078))[-2:] == bytes.fromhex("4F CB")
    stream_vectors(build)
    print(f"REFERENCE: golden=246/246 CRC={packet[-2:].hex()} check=29B1 zero=9E45 ramp=4FCB")


if __name__ == "__main__":
    main()

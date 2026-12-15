package alkaid

import spinal.core._
import spinal.lib._

// 8b/10b 编码器：每个被接受的字节输出一个 10 位符号。
// 数据字节编码为 D.x.y；控制字节当前只使用协议需要的 K28.5（0xBC）。
// running disparity 在每次 symbols.fire 后更新，初始为 RD-。
case class LineEncoder() extends Component {
  val io = new Bundle {
    val bytes   = slave(Stream(LineByte()))
    val symbols = master(Stream(Bits(10 bits)))
  }
  noIoPrefix()

  // false = RD-，true = RD+
  val rd = RegInit(False)

  val rawData = io.bytes.payload.data
  val raw5    = rawData(4 downto 0)
  val raw3    = rawData(7 downto 5)
  val out6    = Bits(6 bits)
  val out4    = Bits(4 bits)

  out6 := 0
  out4 := 0

  when(io.bytes.payload.isK) {
    // K28.5: RD- -> 001111_1010, RD+ -> 110000_0101.
    out6 := Mux(rd, B"6'b110000", B"6'b001111")
    out4 := Mux(rd, B"4'b0101", B"4'b1010")
  } otherwise {
    // 5b/6b：奇数个 1 的码字根据 RD 选择互补版本。
    switch(raw5) {
      is(B"00000") { out6 := Mux(rd, B"011000", B"100111") }
      is(B"00001") { out6 := Mux(rd, B"100010", B"011101") }
      is(B"00010") { out6 := Mux(rd, B"010010", B"101101") }
      is(B"00011") { out6 := B"110001" }
      is(B"00100") { out6 := Mux(rd, B"001010", B"110101") }
      is(B"00101") { out6 := B"101001" }
      is(B"00110") { out6 := B"011001" }
      is(B"00111") { out6 := Mux(rd, B"000111", B"111000") }
      is(B"01000") { out6 := Mux(rd, B"000110", B"111001") }
      is(B"01001") { out6 := B"100101" }
      is(B"01010") { out6 := B"010101" }
      is(B"01011") { out6 := B"110100" }
      is(B"01100") { out6 := B"001101" }
      is(B"01101") { out6 := B"101100" }
      is(B"01110") { out6 := B"011100" }
      is(B"01111") { out6 := Mux(rd, B"101000", B"010111") }
      is(B"10000") { out6 := Mux(rd, B"100100", B"011011") }
      is(B"10001") { out6 := B"100011" }
      is(B"10010") { out6 := B"010011" }
      is(B"10011") { out6 := B"110010" }
      is(B"10100") { out6 := B"001011" }
      is(B"10101") { out6 := B"101010" }
      is(B"10110") { out6 := B"011010" }
      is(B"10111") { out6 := Mux(rd, B"000101", B"111010") }
      is(B"11000") { out6 := Mux(rd, B"001100", B"110011") }
      is(B"11001") { out6 := B"100110" }
      is(B"11010") { out6 := B"010110" }
      is(B"11011") { out6 := Mux(rd, B"001001", B"110110") }
      is(B"11100") { out6 := B"001110" }
      is(B"11101") { out6 := Mux(rd, B"010001", B"101110") }
      is(B"11110") { out6 := Mux(rd, B"100001", B"011110") }
      is(B"11111") { out6 := Mux(rd, B"010100", B"101011") }
    }

    // 6b/4b 结束后的中间 RD。
    val rdAfter6 = Mux(CountOne(out6) === 3, rd, !rd)

    // 3b/4b：D.x.7 的两个版本还需避免连续 5 个相同位。
    switch(raw3) {
      is(B"000") { out4 := Mux(rdAfter6, B"0100", B"1011") }
      is(B"001") { out4 := B"1001" }
      is(B"010") { out4 := B"0101" }
      is(B"011") { out4 := Mux(rdAfter6, B"0011", B"1100") }
      is(B"100") { out4 := Mux(rdAfter6, B"0010", B"1101") }
      is(B"101") { out4 := B"1010" }
      is(B"110") { out4 := B"0110" }
      is(B"111") {
        when(out6(0)) {
          out4 := Mux(rdAfter6, B"0001", B"0111")
        } otherwise {
          out4 := Mux(rdAfter6, B"1000", B"1110")
        }
      }
    }
  }

  // 6b 或 4b 子块只要包含非零 disparity，就把运行差异翻到另一侧。
  val rdAfter6 = Mux(CountOne(out6) === 3, rd, !rd)
  val rdAfter4 = Mux(CountOne(out4) === 2, rdAfter6, !rdAfter6)

  io.symbols.valid   := io.bytes.valid
  io.bytes.ready     := io.symbols.ready
  io.symbols.payload := out6 ## out4

  when(io.bytes.fire) {
    rd := rdAfter4
  }
}

package alkaid

// SpinalHDL 核心库提供硬件类型、寄存器、组合逻辑和模块定义等功能。
import spinal.core._
// SpinalHDL 通用库提供 Stream 握手接口以及 CountOne 等工具。
import spinal.lib._

// 8b/10b 编码器：将每个 8 位输入字节转换为一个 10 位线路编码符号。
// 普通数据编码为 D.x.y，其中 x 对应输入低 5 位，y 对应输入高 3 位。
// 控制码使用本项目需要的 K28.5（0xBC），用于发送链路的空闲状态。
// 编码时根据运行差异 RD 选择码字，使线路中 1 和 0 的数量长期趋于平衡。
// 编码和握手为组合逻辑，RD 使用寄存器保存，并在一次传输完成后更新。
case class LineEncoder() extends Component {

  // 一、输入输出接口
  val io = new Bundle {
    // 输入 Stream：包含 8 位 data、控制码标志 isK，以及 valid/ready 握手信号。
    val bytes   = slave(Stream(LineByte()))

    // 输出 Stream：包含 10 位编码结果 payload，以及 valid/ready 握手信号。
    val symbols = master(Stream(Bits(10 bits)))
  }
  // 生成 Verilog 时去掉端口名称的 io_ 前缀，便于与其他模块连接。
  noIoPrefix()

  // 二、运行差异寄存器
  // RD（Running Disparity）表示此前已传输符号累计的 1 与 0 的数量差异状态。
  // false 表示 RD-，true 表示 RD+；本设计复位时从 RD- 开始。
  val rd = RegInit(False)

  // 三、输入字节拆分与编码结果定义
  val rawData = io.bytes.payload.data
  // 低 5 位参与 5b/6b 编码，高 3 位参与 3b/4b 编码。
  val raw5    = rawData(4 downto 0)
  val raw3    = rawData(7 downto 5)
  // 两个组合逻辑信号：分别保存低 5 位和高 3 位对应的编码结果。
  val out6    = Bits(6 bits)
  val out4    = Bits(4 bits)

  // 为组合逻辑设置默认值，后面的条件分支会根据输入覆盖它们。
  out6 := 0
  out4 := 0

  // 四、根据 isK 判断是控制码还是普通数据码
  // when/otherwise 描述硬件条件选择，综合后形成相应的组合逻辑。
  when(io.bytes.payload.isK) {
    // 当前控制码路径统一输出 K28.5，不再根据 rawData 查找其他 K 码。
    // K28.5 有两组互补码字：RD- 对应 001111_1010，RD+ 对应 110000_0101。
    // Mux(条件, 真时取值, 假时取值) 根据当前 rd 分别选择前 6 位和后 4 位。
    out6 := Mux(rd, B"6'b110000", B"6'b001111")
    out4 := Mux(rd, B"4'b0101", B"4'b1010")
  } otherwise {
    // 五、普通数据的 5b/6b 编码
    // 低 5 位一共有 32 种输入组合，通过 switch 查表得到对应的 6 位码字。
    // 固定码字直接赋值；需要区分 RD 的码字使用 Mux 选择对应版本。
    // 以下编码表的每一行对应 D.x.y 中的一个 x 值（0～31）。
    switch(raw5) {
      // 例如 x=0：RD+ 时选择 011000，RD- 时选择 100111。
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

    // 六、计算完成前 6 位编码后的中间 RD，供后续 3b/4b 编码使用。
    // CountOne(out6) 统计 6 位码字中 1 的个数。
    // 恰好有 3 个 1 时，1 与 0 的数量相等，当前 RD 保持不变；否则按本编码逻辑翻转 RD。
    // rdAfter6 是组合逻辑结果，此处没有写入 RD 寄存器。
    val rdAfter6 = Mux(CountOne(out6) === 3, rd, !rd)

    // 七、普通数据的 3b/4b 编码
    // 高 3 位一共有 8 种输入组合，通过 switch 查表得到对应的 4 位码字。
    // 对于需要区分 RD 的码字，使用完成 5b/6b 后的中间 RD（rdAfter6）进行选择。
    switch(raw3) {
      is(B"000") { out4 := Mux(rdAfter6, B"0100", B"1011") }
      is(B"001") { out4 := B"1001" }
      is(B"010") { out4 := B"0101" }
      is(B"011") { out4 := Mux(rdAfter6, B"0011", B"1100") }
      is(B"100") { out4 := Mux(rdAfter6, B"0010", B"1101") }
      is(B"101") { out4 := B"1010" }
      is(B"110") { out4 := B"0110" }
      is(B"111") {
        // D.x.7 默认用 P7，仅在指定的 x 和中间 RD 组合下选用 A7。
        val alternateNeg = raw5 === 17 || raw5 === 18 || raw5 === 20
        val alternatePos = raw5 === 11 || raw5 === 13 || raw5 === 14
        out4 := Mux(rdAfter6,
          Mux(alternatePos, B"1000", B"0001"),
          Mux(alternateNeg, B"0111", B"1110"))
      }
    }
  }

  // 八、计算完整 10 位符号发送后的下一次 RD
  // 控制码和数据码都经过这里，因此使用最终确定的 out6、out4 统一计算。
  // 6 位码字有 3 个 1 时保持 RD，否则翻转。
  val rdAfter6 = Mux(CountOne(out6) === 3, rd, !rd)
  // 在中间 RD 的基础上继续判断 4 位码字：有 2 个 1 时保持，否则翻转。
  val rdAfter4 = Mux(CountOne(out4) === 2, rdAfter6, !rdAfter6)

  // 九、连接输出及 Stream 握手
  // 输入数据有效时，组合逻辑给出的编码结果也有效。
  io.symbols.valid   := io.bytes.valid
  // 下游能够接收本次编码结果时，才向上游表示可以接收输入字节。
  io.bytes.ready     := io.symbols.ready
  // ## 表示位拼接：out6 放在输出的 bit[9:4]，out4 放在 bit[3:0]，组成 10 位符号。
  io.symbols.payload := out6 ## out4

  // 十、更新运行差异寄存器
  // Stream.fire 等价于 valid && ready，表示本次数据实际完成传输。
  // 只有握手成功，才在时钟有效沿将完整编码后的 RD 写回寄存器。
  // 如果下游暂停接收，则 RD 保持不变，防止同一个字节被重复计入运行差异。
  when(io.bytes.fire) {
    rd := rdAfter4
  }
}

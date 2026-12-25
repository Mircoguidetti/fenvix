// piece e_std
module case_999530648_u0(
  input clk,
  input rst_n,
  input rst,
  input signed [15:0] i1,
  input signed [0:0] i2,
  input [15:0] i3,
  input signed [2:0] i4,
  output [16:0] o_m19_0,
  output [16:0] o_m19_1,
  output [16:0] o_m19_2,
  output [16:0] o_m19_3,
  output [7:0] o_r20,
  output [31:0] o_r22,
  output [0:0] o_m23_0,
  output [0:0] o_m23_1,
  output [0:0] o_m23_2,
  output [0:0] o_m23_3,
  output [0:0] o_m23_4,
  output [0:0] o_m23_5,
  output [4:0] o_r24,
  output [4:0] o_m25_0,
  output [4:0] o_m25_1,
  output [4:0] o_m25_2,
  output [4:0] o_m25_3,
  output [11:0] o_w26,
  output [7:0] o_w31,
  output [7:0] o_w32); // verilator no_inline_module

  function automatic signed [7:0] fn8(input signed [15:0] p5, input [0:0] p6, input [32:0] p7);
    reg [7:0] l9;
    l9 = 0;
    fn8 = p6;
    l9[7:3] = (((p5 | 5'hd) - (~^p7)) ~^ (!p6));
    case (l9[7]) inside
      1'b0, 1'b1: begin
        return fn8;
        if (((p5[5:1] >= p5[p6 +: 1]) ? (31 ? l9 : p6) : (p7[28:4] - l9[0 +: 8]))) begin
          l9[7:1] = ((p6 < p5[7 +: 8]) ? ({p6, p6} < (l9 * p7)) : (l9[4:2] >> $signed(p5)));
          fn8[p6] = ((~(-l9)) | ((l9[2:1] - p5) ~^ (p5[3:2] - 8'h0)));
        end else begin
          fn8[$unsigned(3'(p5[9:2])) +: 2] = p5[5:5];
          fn8[$unsigned(5) +: 1] = (((p5[9:8] & l9[p6 +: 3]) inside {4, 6, 0}) < $signed((l9 || l9[0 +: 8])));
          l9[2:0] = (((p7 ? p6 : 211) + (p7 || p6)) << (~l9));
        end
        l9 = p7;
      end
      1'b1: begin
        for (int i10 = 0; i10 < 1; i10++) begin
          fn8 = (!(70'h0 <<< (i10 == p5)));
          fn8 = ({(16'hffff ~^ p7), (p6 - l9)} | i10[24:15]);
        end
      end
      1'b1: begin
        fn8 = (|$signed(p7[28 +: 3]));
        fn8 = 1;
      end
      default: begin
        l9 = ({70'sh197f77b7e676a02661, {4{p7[6:0]}}} ~^ {(l9 ? p7[30:8] : l9), (+l9)});
        for (int i11 = 0; i11 < 1; i11++) begin
          l9 = $signed(((l9 & p6) ^ (p6 ? p5 : p5)));
        end
        fn8 = (((l9 / (p7[(($unsigned((p5[p6 +: 4] >>> p7))) % 33)] | 1'b1)) & (l9 >> p6)) ~^ (p7 - {1{l9}}));
      end
    endcase
    for (int i12 = 0; i12 < 6; i12++) begin
      fn8 = (p5 & (~$unsigned(p7)));
      fn8 = i12[(($unsigned((p5[p6 +: 3] - i12[(($unsigned({l9[1:1], i12[8 +: 2]})) % 29) +: 4]))) % 30) +: 3];
    end
  endfunction
  function automatic signed [0:0] fn16(input signed [15:0] p13, input signed [3:0] p14, input [32:0] p15);
    reg [2:0] l17;
    l17 = 0;
    fn16 = {p15, 1'h1};
    case (p15[7:3]) inside
      5'b00000, 5'b00010: begin
        if (((p14 ? 2'h3 : l17[2:0]) | (p13[13:6] === 33'h1ffffffff))) begin
          fn16 = ((p15 ? p15[21 +: 3] : p13) ? ($unsigned(p14) ~^ {1{p14}}) : ((l17[0 +: 3] % (l17 | 1'b1)) | p14));
        end else begin
          return fn16;
        end
      end
      5'b10010: begin
        for (int i18 = 0; i18 < 1; i18++) begin
          l17 = (((l17 || i18) * (p14[0 +: 3] / (16'h4745 | 1'b1))) || p15);
          fn16 = fn8(((p14 - 8'h0) ^ (i18[9 +: 8] ? p15[(($unsigned((i18 === p14[0:0]))) % 33)] : p15)), ((p13 <= p13[l17]) ? {p15, p15} : (p15[(($unsigned((-p13))) % 30) +: 4] / (p13 | 2'sb01))), 64'h1);
        end
      end
      5'b10000: begin
        l17 = ((p14 % ((p15 * p13) | 1'b1)) + p14);
        fn16 = (8'(l17) ? ((~l17[(($unsigned((p14[(($unsigned({l17[0 +: 3], l17[0 +: 3]})) % 4)] ? p13 : p15[l17 +: 2]))) % 3)]) !== $signed(p15)) : ((~^l17) != (~255)));
        if (((4 ^ p15[12]) ^ {p13[(($unsigned(121)) % 16)], p13, p14})) begin
          return fn16;
          fn16 = (p13[(($unsigned(p13)) % 14) +: 3] + 40'((p13 ^ p13[3:1])));
        end else begin
          fn16 = ((&(1 >= p13)) - ((p15[7:5] ~^ p14) - (~p14[(($unsigned((p13 - l17[(($unsigned(1'h1)) % 2) +: 2]))) % 4)])));
          l17 = $signed(({p15, p14} % ((l17 * p13) | 1'b1)));
          fn16 = (((p13 >> p15) || (31'h40000000 ~^ l17[0 +: 3])) * ((p14 ~^ p15) ? p13[12] : (l17[2:1] >> p14)));
        end
      end
      default: begin
        if (((l17 == l17[(($unsigned((+l17))) % 3)]) - (16'sh8000 & p14))) begin
          fn16 = $unsigned($signed((l17[1:1] ^ p13[(($unsigned(p14)) % 16)])));
        end else begin
          fn16 = (!((4'hd === p14) - p13[l17 +: 3]));
        end
      end
    endcase
    if (((16'sh9cde & p14[(($unsigned((p14[0 +: 4] ? l17 : l17[(($unsigned((~p15[4 +: 8]))) % 2) +: 2]))) % 2) +: 3]) & (p13[(($unsigned((-p13))) % 16)] & p14[3:0]))) begin
      fn16 = ((1'(p14[(($unsigned((p13 | 33'h0))) % 4) +: 1]) ? (p13 | p13) : p14[0 +: 4]) <<< (+l17));
    end else begin
      fn16 = ((p14 & l17[(($unsigned((p15 % (l17[0:0] | 1'b1)))) % 3)]) ? ((p13 & p13) ? p13 : (l17 <= p15)) : p15[24:20]);
      casez (p14)
        4'b00?0: begin
          fn16 = ((p13[3:0] / ({1{p14}} | 1'b1)) & (~(l17[(($unsigned((p14 << 3'sh7))) % 3)] >= l17[0:0])));
          l17[(($unsigned((p15 != p14))) % 3) +: 3] = {((&8'h80) - (p13 * p15[1 +: 4])), ($signed(p15[(($unsigned((p15[3:1] !== p14))) % 31) +: 3]) ? 4'shf : (p14[0 +: 4] + 5'h8)), ((~|p13) ? (~&128) : $signed(p14))};
          fn16 = p13[9:4];
        end
        4'b1?00, 4'b0101: begin
          fn16 = (&({p13[0:0], p15[10:0], p14} % ((p14 >>> 8'h80) | 2'sb01)));
          fn16 = (^({l17[2:2], p13} / ((64'sh5219703b192d8051 + p14) | 2'sb01)));
        end
        4'b??01: begin
          fn16 = (((p15[l17] !== 32'hffffffff) == (~^70'h85b193b7e5bfda7ec)) & 1'sh0);
          fn16 = (|((p13 * l17) * {4{p14}}));
        end
        4'b?010: begin
          fn16 = (((p14 - p14[0 +: 4]) + (p13 ^ l17[0 +: 3])) % ({3{(8'h81 || p13)}} | 1'b1));
          fn16 = ((+{1{p13}}) ~^ ((33'h1ffffffff + p13) > {p15[(($unsigned(p13[12 +: 4])) % 32) +: 2], p13[10 +: 2], 32'd251}));
          fn16 = l17[0 +: 3];
        end
        4'b11?1: begin
          fn16 = ({4{$unsigned(l17)}} % (p13[6:0] | 1'b1));
          l17[$unsigned(2'(p14))] = {((p13[(($unsigned((-p13))) % 9) +: 8] / (p15 | 1'b1)) ? (p13 * p15[12 +: 1]) : (p15[11:10] ~^ 1)), {(p14[(($unsigned(fn8(p13[0:0], l17[(($unsigned((p14 <<< p14))) % 3)], p13))) % 4) +: 1] || l17), (p15 || 1'h1), (p14 ^ p15)}};
          fn16 = {((p14[(($unsigned((p15 * p13))) % 4)] ~^ p15) + (4'hf || p14)), (-(p14[0 +: 4] + p14))};
        end
        default: begin
          l17 = ({1{p15}} ^ {4{(p15[11 +: 1] === p13)}});
          fn16 = ((p13 < (p15[11:0] / (l17[0:0] | 1'b1))) < ((|l17) && (p13 !== l17)));
        end
      endcase
      case (p14[(($unsigned((p15 ? p15 : p15))) % 3) +: 2])
        2'b10: begin
          return fn16;
          fn16 = (|((p14[2:1] !== p15) & (l17 ? l17[0 +: 3] : p13)));
        end
        2'b01: begin
          fn16 = 2'sh0;
          fn16 = {2{{(~l17[0:0]), (p14 - 70'h32ef379749ddee3c7d)}}};
          l17 = {4{((&p13[1:0]) >= {p13, p15, p15})}};
        end
        2'b00, 2'b10: begin
          fn16 = (-((p13[(($unsigned((p14 / (15 | 2'sb01)))) % 13) +: 4] ? p13 : 64'h8000000000000000) >>> (64'she140a536b31d1ec1 ? p15 : p15)));
          fn16 = (((255 & p13) + (~l17)) > 4'shd);
          fn16 = ({(0 % (l17[(($unsigned((p14 * p13[(($unsigned((p14[0 +: 4] !== p13[13:9]))) % 14) +: 3]))) % 3) +: 1] | 1'b1)), (+p13)} - ((p13[(($unsigned($signed(p13))) % 14) +: 3] == p14) - (-p14)));
        end
        default: begin
          l17[0:0] = ({2{(2'h1 & p15)}} >> {p13, l17});
          l17 = $unsigned((+(33'h100000000 >> p14)));
        end
      endcase
    end
    fn16 = 3'h0;
  endfunction
  reg [16:0] m19 [0:3];
  reg [7:0] r20;
  reg [7:0] t21;
  reg [31:0] r22;
  reg signed [0:0] m23 [0:1] [0:2];
  reg signed [4:0] r24;
  reg [4:0] m25 [0:3];
  struct packed { logic  [3:0] f0; logic signed [7:0] f1; } w26;
  wire [7:0] w31;
  reg signed [7:0] w32;
  always_comb begin
    w26 = $unsigned(i2);
    if (((!128) | (m25[3] < r20))) begin
      casez (m19[3][14:6])
        6'b?01000: begin
          w26.f0 = $signed(((w26 == i4) << (w26.f1 * 0)));
        end
        6'b001011, 6'b010000: begin
          w26[10:8] = (^((+m19[(($unsigned((i1 ? i1 : w26))) % 4)]) * (i1[(($unsigned($unsigned(m25[(($unsigned((i1 % (w26.f0 | 1'b1)))) % 4)]))) % 16)] ? 33'sh1 : m19[(($unsigned((70'h0 === i2))) % 4)])));
          w26.f0 = (({4{r22[(($unsigned((i2 | m19[(($unsigned((|m19[2]))) % 4)]))) % 31) +: 2]}} >> (r20 >>> 2'h2)) === ((m23[(($unsigned({r20[3:0], 31'h0, r20})) % 2)][1] || i1) > 0));
          w26[(($unsigned({i4[1:1], r22})) % 12)] = $signed(r20[5:0]);
        end
        6'b001?11: begin
          w26[2:2] = ((~^i3) / ((~(i1[14:6] % (w26.f0 | 1'b1))) | 1'b1));
          w26[(($unsigned(i2)) % 12) +: 2] = (i2 + ((m23[(($unsigned((32'hea6093fc * m19[3]))) % 2)][(($unsigned((~|r22))) % 3)] / (m19[(($unsigned(i1)) % 4)][7:2] | 1'b1)) >>> (+r22)));
          w26.f1 = (((m23[(($unsigned((i3[1:0] % (3'sh3 | 2'sb01)))) % 2)][(($unsigned({i2, r20[5:1]})) % 3)] | i3[6 +: 1]) >>> (r24 ^ r24)) * r22);
        end
        6'b010010, 6'b001110: begin
          w26.f0 = ($unsigned(fn8(i4[0 +: 3], m19[1], r20[(($unsigned({m23[(($unsigned((+m23[1][0]))) % 2)][(($unsigned((i2 && i1[0 +: 3]))) % 3)], 70'sh1})) % 8)])) ~^ fn16($unsigned(r24[3:2]), (r24 & 31'sh40000000), (r20 ? m19[0] : m25[(($unsigned((|i1[5 +: 1]))) % 4)])));
          w26.f0 = {3{fn16((w26 ~^ i3), (r22[2:2] * m25[(($unsigned((m19[(($unsigned((i4 / (33'h100000000 | 1'b1)))) % 4)] ^ i4))) % 4)]), r20)}};
        end
      endcase
      if (m25[(($unsigned((70'h3dbeebf4478ce09090 - w26))) % 4)]) begin
        w26[11:2] = (fn8((31'h40000000 / (r22[18 +: 4] | 1'b1)), (~70'sh16aec98445a2a600ff), (i4 | i1)) * (40'(i2) + (m23[0][(($unsigned(m19[(($unsigned((i1 ^ i2))) % 4)][5:0])) % 3)] !== m25[1])));
        w26.f0 = ((40'(m25[1]) & (w26.f1 && 1'h0)) << (3'sh4 - m19[(($unsigned({m23[(($unsigned((^r20[1 +: 2]))) % 2)][(($unsigned((70'sh3fffffffffffffffff ~^ 3'h7))) % 3)], 32'd1})) % 4)][10:10]));
        w26.f0 = (((i3 !== m25[(($unsigned({i4[(($unsigned({w26, i1})) % 3)], 32'd1})) % 4)]) + (r22[(($unsigned((i1 == i4[2:1]))) % 32) +: 1] ? 2'sh0 : i3[7:5])) != ((i4[0 +: 3] < i2) == (~|w26[(($unsigned(m23[1][(($unsigned((r22[27] && i1[10 +: 2]))) % 3)])) % 10) +: 3])));
      end else begin
        w26.f1 = 1'h0;
        w26.f0 = {2{(|(i1 ~^ i2))}};
      end
    end else begin
      w26.f1 = (~^{(i4 | 64'h8000000000000000), (w26.f1 | i3[(($unsigned({64'hffffffffffffffff, 70'h200000000000000000})) % 16)])});
      w26 = (^(40'(m25[(($unsigned(fn16(i1, 141, m19[(($unsigned((w26.f0 - i1))) % 4)]))) % 4)]) - $unsigned(255)));
    end
  end
  always @(posedge clk) begin
    casez (i3[(($unsigned((m25[0][0:0] ^ i4))) % 14) +: 3])
      3'b101: begin
        m19[(($unsigned(i3[4:4])) % 4)] <= (((r20 ~^ r20[(($unsigned(r22[15:13])) % 6) +: 3]) & (r22 <<< i3)) - (~(8'shff || r22)));
      end
      3'b0?1, 3'b001: begin
        m19[(($unsigned((i2 ? m25[(($unsigned((w26.f1 < m19[1]))) % 4)] : m19[(($unsigned((i3[1 +: 8] - m25[3]))) % 4)][2:1]))) % 4)] <= (i1[(($unsigned({i3, 16'h8000})) % 13) +: 4] << i3);
        if (((i2 * r24) - (~r20[(($unsigned((i3[12:0] / (m25[(($unsigned((m25[2] ~^ m23[1][2]))) % 4)] | 1'b1)))) % 7) +: 2]))) begin
          m19[(($unsigned((i3[11:10] << r22))) % 4)] <= ((m25[(($unsigned((r22 ? w26.f1 : 8'h80))) % 4)] && r20) ? ((+w26.f0) < i1) : (r20 ? (m19[(($unsigned(i1)) % 4)] <= i4) : (r20 - i1[9:3])));
        end
        if ({(|i2), (r22[(($unsigned($signed(m23[(($unsigned((r24[0 +: 5] !== m19[2]))) % 2)][(($unsigned(fn8(m23[1][1], 3'sh7, i3[4:3]))) % 3)]))) % 31) +: 2] / (31'sh7ec978a9 | 2'sb01))}) begin
          m19[(($unsigned((m25[(($unsigned(i2)) % 4)] >> m23[(($unsigned((w26 ? i4 : i3[13 +: 1]))) % 2)][(($unsigned(w26)) % 3)]))) % 4)][1:1] <= 4'h8;
        end else begin
          m19[$unsigned(2'((r24[(($unsigned({i4[2:0], r22[26 +: 3]})) % 5)] || i3)))] <= ((-(m25[0][2:2] / (r20[5:5] | 1'b1))) - ((w26.f0 || m25[(($unsigned((^r24))) % 4)]) ? (i1[5:2] >>> r20) : (r24[(($unsigned((|4'hf))) % 5)] & i3)));
          m19[0] <= {((167 === 33'sh10dce9311) % ((i3 && i4) | 1'b1)), (-(+5'h0))};
          m19[(($unsigned((r20 + r24[0 +: 4]))) % 4)][15:13] <= ((r20[4] !== (r24 ? w26[11:10] : i3)) > ((~|r24[1 +: 1]) / ((w26[8:4] - r22) | 1'b1)));
        end
      end
      default: begin
        if (((i1 % (8'hfe | 1'b1)) + (r22 - w26))) begin
          m19[(($unsigned({4{i4[0 +: 3]}})) % 4)] <= (((m19[3] | i4[(($unsigned((i1 | r24))) % 2) +: 2]) >>> fn16(r24[1 +: 4], m19[2], 70'h3fffffffffffffffff)) + ((w26.f1 + m23[(($unsigned((r22[(($unsigned($signed(r24[1:0]))) % 32)] ? i1[(($unsigned(17'(r24))) % 15) +: 2] : m19[2]))) % 2)][(($unsigned(8'h0)) % 3)]) > (m25[(($unsigned((-m23[(($unsigned((m25[1] + i1[3:2]))) % 2)][(($unsigned((|r24))) % 3)]))) % 4)] ? w26[(($unsigned((i2 * i1))) % 9) +: 4] : m25[(($unsigned((i1[7:1] >> 8'h0))) % 4)])));
          m19[$unsigned(2'((m25[(($unsigned((~i3))) % 4)][1:0] % (r24 | 2'sb01))))] <= (((w26 + i3) ? (i3 ? i2 : 32'h80000000) : (4'h8 ? m19[3] : w26.f1)) > m19[(($unsigned((5'h7 && i4))) % 4)]);
          m19[3][5:0] <= {1{((1 ~^ m25[(($unsigned((w26.f1 >>> 3'h0))) % 4)][2:1]) != {3{i3[8 +: 3]}})}};
        end
      end
    endcase
  end
  always @(posedge clk or posedge rst) begin
    if (rst) begin
      r20 <= 8'hff;
    end else begin
      r20[4:3] <= (((31'h0 & i4[0 +: 3]) || (w26[0] >>> i3)) || w26.f1);
      t21 = (~((t21 % (t21 | 1'b1)) + r20));
    end
  end
  always @(negedge clk or negedge rst_n) begin
    if (!rst_n) begin
      r22 <= 32'h36ac09ed;
      for (int q0 = 0; q0 < 2; q0++) for (int q1 = 0; q1 < 3; q1++) m23[q0][q1] <= 1'h0;
    end else begin
      m23[(($unsigned((r22 + i1))) % 2)][(($unsigned((w26.f0 & 64'hba1ae5a7064ae95a))) % 3)] <= (~r22);
      r22[(($unsigned($signed(r24))) % 32) +: 4] <= $unsigned(((7 ^ r20) ~^ (i4 << m23[0][(($unsigned((r20 + w26[(($unsigned((-i4))) % 9) +: 4]))) % 3)])));
    end
  end
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      r24 <= 5'h19;
      m25 <= '{default: 5'h1d};
    end else begin
      if (m25[2]) begin
        m25[$unsigned(2'((r20 >>> i2)))] <= {3{(i4 || (i2 + 3'h7))}};
      end else begin
        m25[(($unsigned($unsigned(m19[1]))) % 4)] <= ((r20[2 +: 4] % ((i3 & i3[(($unsigned((1'h1 - w26.f0))) % 15) +: 2]) | 1'b1)) >= i4);
        if (((5'sh1 != i4[0 +: 3]) | {1{r24}})) begin
          r24[3:2] <= w26.f1;
        end else begin
          r24 <= r24;
          m25[1] <= (m23[(($unsigned((m25[(($unsigned((m19[1] + i2))) % 4)] || w26[10:0]))) % 2)][2] || ((3 !== 33'h1ffffffff) * r24));
        end
      end
      m25[(($unsigned(w26.f0)) % 4)] <= {{m19[(($unsigned(fn16(i2, m25[(($unsigned((i1[6 +: 8] >> 8'h13))) % 4)], 0))) % 4)], m19[(($unsigned(fn8(i1, i2, r24[0 +: 5]))) % 4)][13:0], (r22[(($unsigned((i4 ? r24 : 3))) % 29) +: 4] > m25[(($unsigned((-r20[(($unsigned({4{m19[0]}})) % 8)]))) % 4)])}, r20};
      r24 <= (r20 >> (r22 <= m23[1][1]));
      case ((r22[(($unsigned((i3 ^ m25[(($unsigned($signed(i2))) % 4)][4:4]))) % 32)] / (i3[(($unsigned((i1 <<< i3))) % 16)] | 1'b1)))
        1'b0: begin
          if (({32'd1, w26, i2} ? w26.f0 : (i4[(($unsigned((i4[2] * m25[1]))) % 2) +: 2] || 33'h0))) begin
            m25[2][4:0] <= ((1'(r24) && (r22[2 +: 4] - m19[2])) % (fn16((64'hffffffffffffffff * 3'sh0), (m19[(($unsigned((m23[0][(($unsigned((i3 >= i1))) % 3)] + w26))) % 4)] ? m19[1] : m23[(($unsigned((2 - r20[0 +: 8]))) % 2)][(($unsigned((i2 >> i1))) % 3)]), (i2 - r24)) | 2'sb01));
          end else begin
            r24 <= (((w26.f0 ? i3 : r24[2:0]) || (i2 ~^ i4)) || 3'((r22 <<< r22[(($unsigned((w26.f0 || 8'shff))) % 32)])));
            r24 <= ((!fn16(r24[3:1], r20, w26)) ^ ((w26[(($unsigned((i1 * 16'shffff))) % 10) +: 3] >= i3) - (m19[2] >>> i3)));
          end
          for (int i27 = 0; i27 < 5; i27++) begin
            r24 <= i27;
          end
        end
        1'b0: begin
          for (int i28 = 0; i28 < 5; i28++) begin
            m25[1][4:3] <= (~{(r22 < 2'sh1), {2{m25[3]}}});
          end
          m25[(($unsigned(i1)) % 4)] <= (-$signed(i1[(($unsigned((2'h2 >> m19[0]))) % 9) +: 8]));
          r24 <= ((w26.f1 > 0) ? {4{(i1 || m25[(($unsigned({w26.f1, i3[1 +: 8]})) % 4)][0:0])}} : (~{m19[(($unsigned((^i3))) % 4)], w26[(($unsigned((i1[(($unsigned((w26.f1 !== i3))) % 14) +: 3] || r20))) % 12)]}));
        end
        1'b1: begin
          m25[(($unsigned((5'sh1c - 1))) % 4)] <= (($signed(i3) + (31'h32e8e957 <= w26)) + r22);
        end
        1'b1: begin
          for (int i29 = 0; i29 < 3; i29++) begin
            if ($unsigned(i2)) continue;
            m25[0][4:4] <= (((&i4) ? i4 : (70'h11d6994409fe3ec218 >> i3)) <<< (m23[(($unsigned((i1 >> i2))) % 2)][(($unsigned({i29[(($unsigned({i3, m23[1][1], i4})) % 32) +: 1], i4})) % 3)] > 2'sh1));
          end
          if (i3[(($unsigned((5'sh1f | w26.f1))) % 13) +: 4]) begin
            r24 <= i3[5:4];
          end
        end
        1'b0: begin
          m25[(($unsigned((m19[(($unsigned((i4 > r22))) % 4)] >>> i1[(($unsigned((i2 ? i4[1:0] : 1))) % 15) +: 2]))) % 4)] <= (((8'sh0 ? w26 : r20[(($unsigned((2'sh0 | i4))) % 6) +: 3]) << (m19[0] | m23[1][2])) != {1{{i2, r22[17:12]}}});
          for (int i30 = 0; i30 < 5; i30++) begin
            m25[(($unsigned((m25[(($unsigned(8'(33'h0))) % 4)] - i1[5:4]))) % 4)] <= (({i4[0 +: 3], i2} !== (105 ^ r22)) - r22[(($unsigned($unsigned(3'h0))) % 25) +: 8]);
            m25[(($unsigned((m23[1][(($unsigned((w26[10 +: 1] + i1))) % 3)] || m19[(($unsigned(8'(i3[15:2]))) % 4)]))) % 4)][3:1] <= (({i4, r24} ? (m25[(($unsigned((m19[(($unsigned((-31'h7fffffff))) % 4)][5:1] ? 8'h28 : 0))) % 4)][2:2] <<< 16'sh881f) : r24) && ((~r24) + (i2 << 5'sh1)));
          end
          r24 <= ((+(~i3[5:5])) > ((w26[1 +: 8] + i4[0 +: 3]) ^ (m25[2] && w26)));
        end
        1'b1: begin
          case (i4) inside
            3'b111, 3'b010: begin
              r24[3:1] <= (~((i4[2:1] >>> 31'h7fffffff) && (~w26)));
            end
            3'b110: begin
              {r24, m25[(($unsigned($signed(5'h1f))) % 4)]} <= ($unsigned(i3) | (~33'sh7d89512a));
              m25[$unsigned(2'((i4 + m23[(($unsigned((r22 >> r24))) % 2)][(($unsigned((r24 ? i4[0] : r22[22:21]))) % 3)])))] <= i3;
            end
            3'b001: begin
              r24 <= ($unsigned((~64'shffffffffffffffff)) + ((m19[1] ? m23[(($unsigned((i1 ? r24[2:1] : 175))) % 2)][(($unsigned({r24, 32'h88856c90, i4})) % 3)] : i3) === (i2 - r20)));
            end
            default: begin
              m25[(($unsigned((m19[(($unsigned((m23[1][1] == r22))) % 4)] + m23[0][(($unsigned((r20[5:0] <= r22))) % 3)]))) % 4)] <= (-(~&(0 ? r20 : m23[1][(($unsigned((r24[(($unsigned((i1 < 8'sh4e))) % 2) +: 4] ^ i2))) % 3)])));
              m25[(($unsigned({1{r22[26:16]}})) % 4)][4:3] <= (&(r20 | (w26.f0 || m25[(($unsigned((i4 != m25[3]))) % 4)])));
              m25[(($unsigned(i3)) % 4)] <= ((i3 + (i4 >> i4[0 +: 3])) || ((1 >>> 33'sh100000000) ? (m25[2] ? i2 : r20[(($unsigned($signed(w26))) % 5) +: 4]) : (r24 ? w26.f0 : r24)));
            end
          endcase
        end
        default: begin
          r24[(($unsigned((-8'shff))) % 5) +: 5] <= ($unsigned((70'h200000000000000000 | 1)) ~^ ({i3[15], i2, m19[(($unsigned((4'sh0 * r22[(($unsigned((w26.f1 || m25[3][2:2]))) % 30) +: 3]))) % 4)]} + (m19[2][4:1] && i1[(($unsigned((r20[(($unsigned(r22)) % 8)] != i2))) % 16)])));
          if (((i3[6:1] << i4[2:2]) <<< {r22, i3[(($unsigned({4{m19[0]}})) % 16)], r20})) begin
            m25[(($unsigned((r24 ~^ i4[0 +: 3]))) % 4)] <= r22[24 +: 4];
            m25[(($unsigned((i4 * r24[0 +: 5]))) % 4)] <= {(~&(m23[1][(($unsigned({i1, 8'sh80})) % 3)] - w26.f1)), ((r20 >>> 4'h8) ? (w26.f1 >>> i1[(($unsigned((^i3))) % 14) +: 3]) : (2'h2 | i1[(($unsigned((i3[(($unsigned($unsigned(i1[7 +: 4]))) % 14) +: 3] && i1[(($unsigned((~|70'sh3fffffffffffffffff))) % 9) +: 8]))) % 13) +: 4])), ((|i4) ? (i2 || m23[0][(($unsigned((m19[2] - m23[(($unsigned((m19[2] * w26.f1))) % 2)][(($unsigned((~m25[1]))) % 3)]))) % 3)]) : {m19[(($unsigned({2{33'sh1e67e3e21}})) % 4)], m23[(($unsigned((m19[1][5:4] === m19[(($unsigned((r22 - m23[1][0]))) % 4)]))) % 2)][2]})};
            m25[1][4:4] <= (~|((i1 << r20[0 +: 8]) && (m19[(($unsigned((64'h8000000000000000 & i4[1]))) % 4)] + r24[3 +: 2])));
          end else begin
            {r24, m25[(($unsigned((i3 >>> i1))) % 4)]} <= (r22 ? ((m19[0] + r20) != (r20[3 +: 1] + i3[13])) : (-(m23[(($unsigned((+m25[(($unsigned((0 + w26[3 +: 2]))) % 4)]))) % 2)][(($unsigned((-m23[(($unsigned(40'(r20))) % 2)][2]))) % 3)] ^ r20)));
            m25[(($unsigned((~&r24[2:2]))) % 4)] <= (&{(3'sh2 ? r22 : r22[24:5]), (r20[5 +: 3] + r20)});
            r24[$unsigned(2) +: 5] <= (-((m23[0][0] != 3'h1) | (m23[1][(($unsigned((i3 ? m25[3] : r24))) % 3)] ? m25[(($unsigned((i2 / (r22 | 1'b1)))) % 4)][0:0] : r20)));
          end
          r24 <= (((m19[1] ? m23[(($unsigned((i1 ? w26[8 +: 2] : m19[(($unsigned(r20)) % 4)]))) % 2)][(($unsigned((r24 ? i1 : i3))) % 3)] : i2) >>> (r22 ^ m23[(($unsigned((i2 >= i1))) % 2)][(($unsigned((m19[2][8:5] >> i1))) % 3)])) || ((i1[(($unsigned((~m23[0][(($unsigned({1{r24}})) % 3)]))) % 15) +: 2] <<< i1[15:10]) | i2));
        end
      endcase
    end
  end
  assign w31 = ((i3 & w26) ? ((m23[(($unsigned({2{i4[0 +: 3]}})) % 2)][(($unsigned((r20 ? i2 : w26))) % 3)] * r22[(($unsigned({3{i3}})) % 32) +: 1]) << (w26 ~^ m23[(($unsigned(w26.f1)) % 2)][(($unsigned((i2 + m25[(($unsigned((w26.f1 >> i4[1 +: 2]))) % 4)][1:0]))) % 3)])) : ((i1[(($unsigned(40'(64'sh29428cb490e92798))) % 13) +: 4] ^ i4[0 +: 2]) === (~r24)));
  always @* begin
    w32 = $signed(w26);
    if (((i3[14:6] >> m19[(($unsigned((m23[1][(($unsigned((64'h1 <= m23[1][1]))) % 3)] <<< i1))) % 4)]) && (r20[1 +: 2] ^ m25[2][4:1]))) begin
      w32[$unsigned(3'((m23[0][(($unsigned((m23[1][0] ~^ 2'sh1))) % 3)] ? m25[1] : w31)))] = i2;
      if (3'((16'h0 / (8'h0 | 1'b1)))) begin
        w32[$unsigned(3'((i2 - r20[(($unsigned((m25[1] !== w31))) % 7) +: 2]))) +: 4] = ((-(r24 ? r20 : r20)) | (|(~i2)));
        w32 = (w31 ~^ ((w32[2 +: 3] ? 32'sh1 : i4) ? 40'(i1) : (r22[7] || r24[0 +: 5])));
      end else begin
        w32 = ({1{{r20[0], w32[3:3]}}} - {$signed(i1[(($unsigned(8'(i2))) % 9) +: 8]), (i2 && r24[(($unsigned($unsigned(i1[(($unsigned((m23[1][1] + m25[1]))) % 16) +: 1]))) % 2) +: 4])});
        w32[$unsigned(3'((m19[(($unsigned((w31 + r22))) % 4)][4:4] === r24))) +: 5] = ({2{(i4 <<< w26.f1)}} % (31'h0 | 1'b1));
      end
    end else begin
      if (((i4 && 2) - i3)) begin
        w32[(($unsigned((w31 - w32))) % 8) +: 5] = (((-i3[4 +: 8]) - (-i2)) ^ ((w32[3:1] ^ w32) ? (|w32[(($unsigned(r20[6])) % 6) +: 3]) : (32'hb1f2bfcf >= 3'h0)));
      end
    end
  end
  assign o_m19_0 = m19[0];
  assign o_m19_1 = m19[1];
  assign o_m19_2 = m19[2];
  assign o_m19_3 = m19[3];
  assign o_r20 = r20;
  assign o_r22 = r22;
  assign o_m23_0 = m23[0][0];
  assign o_m23_1 = m23[0][1];
  assign o_m23_2 = m23[0][2];
  assign o_m23_3 = m23[1][0];
  assign o_m23_4 = m23[1][1];
  assign o_m23_5 = m23[1][2];
  assign o_r24 = r24;
  assign o_m25_0 = m25[0];
  assign o_m25_1 = m25[1];
  assign o_m25_2 = m25[2];
  assign o_m25_3 = m25[3];
  assign o_w26 = w26;
  assign o_w31 = w31;
  assign o_w32 = w32;
endmodule

// piece constants
module case_999530648_u1(input clk, input [0:0] a1, input [2:0] a3, input [4:0] a5, input [7:0] a8, input [32:0] a33, input signed [0:0] s1, input signed [2:0] s3, input signed [4:0] s5, input signed [7:0] s8, input signed [32:0] s33, output reg [5:0] q0, output reg [0:0] q1, output reg [31:0] q2, output reg signed [3:0] q3, output reg [30:0] q4, output reg [1:0] q5); // verilator no_inline_module

  localparam P0 = ((4'sh1 ^ 11) ^ 135);
  localparam P1 = 1'h1;
  localparam signed [39:0] P2 = ((P0 && {2{2'(P0)}}) <<< 1'sh1);
  always @(posedge clk) begin
    q0 <= (byte'(101) == (~&('0) % 4'sh4));
    q1 <= int'(|(unsigned'((32'h8a40883f > 1'h1)))) <= s5;
    q2 <= s33 === 40'(&(((4'shd ? 2'h0 : 16'h1fa2) ? +(8'sh40) : (P2 >>> 5'h1))));
    q3 <= (s3 || ~^({2'(P2), 1'(P2)})) % a1;
    q4 <= s1 % (((P2 ^ (185 + 6'sd0)) & P1) & (6'h2f > (P0 < P1)));
    q5 <= ((16'h4be2 == (P1 !== (P1 <<< 4'hf))) <= (((3'd0 <<< 7) > 8'sha) - (4 / 4'hb))) == a5;
  end
endmodule

module case_999530648(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [16:0] o_w0_o_m19_0, output [16:0] o_w0_o_m19_1, output [16:0] o_w0_o_m19_2, output [16:0] o_w0_o_m19_3, output [7:0] o_w0_o_r20, output [31:0] o_w0_o_r22, output [0:0] o_w0_o_m23_0, output [0:0] o_w0_o_m23_1, output [0:0] o_w0_o_m23_2, output [0:0] o_w0_o_m23_3, output [0:0] o_w0_o_m23_4, output [0:0] o_w0_o_m23_5, output [4:0] o_w0_o_r24, output [4:0] o_w0_o_m25_0, output [4:0] o_w0_o_m25_1, output [4:0] o_w0_o_m25_2, output [4:0] o_w0_o_m25_3, output [11:0] o_w0_o_w26, output [7:0] o_w0_o_w31, output [7:0] o_w0_o_w32, output [5:0] o_w1_q0, output [0:0] o_w1_q1, output [31:0] o_w1_q2, output [3:0] o_w1_q3, output [30:0] o_w1_q4, output [1:0] o_w1_q5);
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  wire [23:0] bus0 = {d, e};
  wire [16:0] w0_o_m19_0;
  wire [16:0] w0_o_m19_1;
  wire [16:0] w0_o_m19_2;
  wire [16:0] w0_o_m19_3;
  wire [7:0] w0_o_r20;
  wire [31:0] w0_o_r22;
  wire [0:0] w0_o_m23_0;
  wire [0:0] w0_o_m23_1;
  wire [0:0] w0_o_m23_2;
  wire [0:0] w0_o_m23_3;
  wire [0:0] w0_o_m23_4;
  wire [0:0] w0_o_m23_5;
  wire [4:0] w0_o_r24;
  wire [4:0] w0_o_m25_0;
  wire [4:0] w0_o_m25_1;
  wire [4:0] w0_o_m25_2;
  wire [4:0] w0_o_m25_3;
  wire [11:0] w0_o_w26;
  wire [7:0] w0_o_w31;
  wire [7:0] w0_o_w32;
  case_999530648_u0 u0(.clk(gate), .rst_n(bus0[12]), .rst(~rst_n), .i1(bus0[21:6]), .i2(bus0[6:6] ^ {d, e}), .i3(bus0[22:7]), .i4(bus0[5:3]), .o_m19_0(w0_o_m19_0), .o_m19_1(w0_o_m19_1), .o_m19_2(w0_o_m19_2), .o_m19_3(w0_o_m19_3), .o_r20(w0_o_r20), .o_r22(w0_o_r22), .o_m23_0(w0_o_m23_0), .o_m23_1(w0_o_m23_1), .o_m23_2(w0_o_m23_2), .o_m23_3(w0_o_m23_3), .o_m23_4(w0_o_m23_4), .o_m23_5(w0_o_m23_5), .o_r24(w0_o_r24), .o_m25_0(w0_o_m25_0), .o_m25_1(w0_o_m25_1), .o_m25_2(w0_o_m25_2), .o_m25_3(w0_o_m25_3), .o_w26(w0_o_w26), .o_w31(w0_o_w31), .o_w32(w0_o_w32));
  wire some0 = w0_o_m19_0[0];
  wire [190:0] bus1 = {w0_o_m19_0, w0_o_m19_1, w0_o_m19_2, w0_o_m19_3, w0_o_r20, w0_o_r22, w0_o_m23_0, w0_o_m23_1, w0_o_m23_2, w0_o_m23_3, w0_o_m23_4, w0_o_m23_5, w0_o_r24, w0_o_m25_0, w0_o_m25_1, w0_o_m25_2, w0_o_m25_3, w0_o_w26, w0_o_w31, w0_o_w32, bus0};
  wire [5:0] w1_q0;
  wire [0:0] w1_q1;
  wire [31:0] w1_q2;
  wire [3:0] w1_q3;
  wire [30:0] w1_q4;
  wire [1:0] w1_q5;
  case_999530648_u1 u1(.clk(clk), .a1(bus1[72:72]), .a3(bus1[36:34]), .a5(bus1[166:162]), .a8(bus1[97:90] ^ {d, e}), .a33(bus1[186:154]), .s1(bus1[118:118] ^ {d, e}), .s3(bus1[39:37]), .s5(bus1[142:138]), .s8(bus1[27:20]), .s33(bus1[73:41]), .q0(w1_q0), .q1(w1_q1), .q2(w1_q2), .q3(w1_q3), .q4(w1_q4), .q5(w1_q5));
  assign o_w0_o_m19_0 = w0_o_m19_0;
  assign o_w0_o_m19_1 = w0_o_m19_1;
  assign o_w0_o_m19_2 = w0_o_m19_2;
  assign o_w0_o_m19_3 = w0_o_m19_3;
  assign o_w0_o_r20 = w0_o_r20;
  assign o_w0_o_r22 = w0_o_r22;
  assign o_w0_o_m23_0 = w0_o_m23_0;
  assign o_w0_o_m23_1 = w0_o_m23_1;
  assign o_w0_o_m23_2 = w0_o_m23_2;
  assign o_w0_o_m23_3 = w0_o_m23_3;
  assign o_w0_o_m23_4 = w0_o_m23_4;
  assign o_w0_o_m23_5 = w0_o_m23_5;
  assign o_w0_o_r24 = w0_o_r24;
  assign o_w0_o_m25_0 = w0_o_m25_0;
  assign o_w0_o_m25_1 = w0_o_m25_1;
  assign o_w0_o_m25_2 = w0_o_m25_2;
  assign o_w0_o_m25_3 = w0_o_m25_3;
  assign o_w0_o_w26 = w0_o_w26;
  assign o_w0_o_w31 = w0_o_w31;
  assign o_w0_o_w32 = w0_o_w32;
  assign o_w1_q0 = w1_q0;
  assign o_w1_q1 = w1_q1;
  assign o_w1_q2 = w1_q2;
  assign o_w1_q3 = w1_q3;
  assign o_w1_q4 = w1_q4;
  assign o_w1_q5 = w1_q5;
endmodule

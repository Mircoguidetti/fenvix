//C clk=2@0
module case_65900570(
  input clk,
  input rst_n,
  input signed [15:0] i1,
  input [2:0] i2,
  input [7:0] i3,
  input signed [7:0] i4,
  output [32:0] o_m5_0,
  output [32:0] o_m5_1,
  output [32:0] o_m5_2,
  output [32:0] o_m5_3,
  output [32:0] o_m5_4,
  output [1:0] o_r6,
  output [1:0] o_w7,
  output [95:0] o_w8,
  output [15:0] o_w10,
  output [0:0] o_w11,
  output [15:0] o_w14,
  output [4:0] o_w15,
  output [32:0] o_w17,
  output [11:0] o_w18,
  output [16:0] o_m19_0,
  output [16:0] o_m19_1,
  output [16:0] o_m19_2,
  output [16:0] o_m19_3,
  output [16:0] o_m19_4,
  output [16:0] o_m19_5,
  output [16:0] o_m19_6,
  output [16:0] o_m19_7,
  output [16:0] o_m19_8,
  output [16:0] o_m19_9,
  output [16:0] o_m19_10,
  output [16:0] o_m19_11,
  output [16:0] o_m19_12,
  output [16:0] o_m19_13,
  output [16:0] o_m19_14,
  output [16:0] o_m19_15);
  reg [32:0] m5 [0:4];
  reg signed [1:0] r6;
  reg [1:0] w7;
  reg [95:0] w8;
  struct packed { logic signed [7:0] f0; logic signed [7:0] f1; } w10;
  wire [0:0] w11;
  wire signed [15:0] w14;
  reg signed [4:0] w15;
  reg [32:0] w17;
  reg [11:0] w18;
  reg [16:0] m19 [0:15];
  always @* begin
    w7 = (r6[0 +: 2] <= i1);
    w8 = (i2 * i1);
    for (int i9 = 0; i9 < 5; i9++) begin
      w8 = ((~w8[22:12]) % (($signed(w8) === (r6[(($unsigned(17'(i1))) % 2) +: 1] ? i3 : i4)) | 1'b1));
      w7[(($unsigned((i3 !== i1))) % 2)] = (((i1 + 8'h80) < (m5[1][27:27] & i2)) && 1'((r6 ? m5[w7] : 2'sh1)));
    end
  end
  assign w10 = (((i2 ? r6[0 +: 2] : m5[(($unsigned((m5[(($unsigned((i3[3 +: 1] | i1))) % 5)] / (m5[(($unsigned($signed(70'h3fffffffffffffffff))) % 5)] | 1'b1)))) % 5)][18:8]) ? (251 - i3) : 64'shffffffffffffffff) + $signed((|w7)));
  assign w11 = (w7[1] <= (-(m5[2] & i2)));
  always @(posedge clk) begin
    if (((64'h45d7ae08d2763d8b + i4[i2]) || (m5[w7] ? 33'h1ffffffff : w7[1:1]))) begin
      m5[w11] <= ({4{40'(w11)}} ^ r6[1:1]);
      for (int i12 = 0; i12 < w7; i12++) begin
        m5[w11] <= (!(17'(i1) / ({1{r6[0 +: 2]}} | 1'b1)));
      end
      if (((i2 - i4[i2 +: 1]) >>> (i3[w11 +: 4] != r6[0 +: 1]))) begin
        r6[w11] <= (((w7 + i2) || w10[10:4]) === ((0 % (3'sh4 | 2'sb01)) <<< (4'shb < w11)));
        r6 <= (~^(w11 << (w10 ? i2 : i3)));
        {m5[w7], r6[1:1]} <= {((70'h200000000000000000 >>> i3[0:0]) ? (i4 - i2[0 +: 3]) : w8[43 +: 8]), (!(w8 >> w8[i2]))};
      end
    end else begin
      for (int i13 = 0; i13 < 6; i13++) begin
        if ((i13[3] + w11)) continue;
        m5[w11] <= i3[2 +: 1];
      end
      if ((~&(^i2))) begin
        r6[1:1] <= w7;
        m5[w11] <= (((i4[2:1] >= i1[w11 +: 8]) | i3) | ((i3 & m5[0]) - (2'h1 >>> i2)));
      end
      r6 <= i1;
    end
    r6[0:0] <= (((-r6) / ($unsigned(i2) | 1'b1)) / (((i3[(($unsigned((i2[0 +: 3] % (i1[6:3] | 1'b1)))) % 8)] ^ i3) % ((5'h0 + 31'h0) | 1'b1)) | 1'b1));
  end
  assign w14 = i2;
  always @* begin
    w15 = (~33'h15b6192de);
    case (i3)
      6'b001001: begin
        if (((r6 inside {6, 7, 3}) ? (w11 ? w15[2 +: 1] : w7) : (w8 inside {1, 0, 6}))) begin
          w15[w7 +: 5] = {((i4[(($unsigned((~^16'sh0))) % 8) +: 1] ^ 0) < (r6 * w14[(($unsigned((1 >> m5[4]))) % 13) +: 4])), (+(w7 ? r6[1:1] : 1'h0))};
          w15 = ({(m5[w7][16:11] < w14), (w8 >>> r6[0:0])} ^ 8'((!w8[47 +: 3])));
          w15 = (~(m5[w7] <<< (w14 - 8'sh0)));
        end else begin
          w15[3:2] = (((32'ha4957f8e ? i2[0 +: 3] : w14[9:3]) ? (i2 ~^ w10) : (~w10)) - w8[26]);
          w15[1:0] = (~({4{31'sh7fffffff}} >>> (i1 | i3)));
          w15[(($unsigned((i2[1:0] ^ w10[w11]))) % 5)] = {3'({i3[w7 +: 3], i1}), (~(16'hffff * w11))};
        end
        w15[(($unsigned((~w8))) % 5)] = 1'h1;
        case (i3[1:1])
          1'b1: begin
            w15[4:4] = ((w15 <<< 1'sh1) ? ((m5[2] ? w11 : w15[2 +: 2]) >> 0) : {(&w8[w11 +: 1]), (w7 + i1), {w7[0:0], w7, 32'd1}});
            w15 = (((i4[0:0] + w11) ~^ $unsigned(w11)) + i1);
            w15[w7 +: 5] = (((w7 ? i4 : i3) + (w10.f1 < i1[w7 +: 8])) - ((w15 ^ w8[52]) & (w15 ? m5[(($unsigned({3'h0, w11})) % 5)][14:9] : i4[0 +: 8])));
          end
          1'b1: begin
            w15 = {($unsigned(w11) != (w15[(($unsigned((w7 ? m5[w7] : w14))) % 4) +: 2] % (w8[36:15] | 1'b1))), ((~31'h0) - (70'sh1 ? i3[7:4] : i1)), w7[w11]};
            w15 = (~&w7);
          end
          1'b0: begin
            w15[3:1] = w11;
            w15[4:4] = (((w10.f0 * i4[2 +: 4]) == (i3 && 32'h1)) * (w7 && (i4[0 +: 4] ? r6[0 +: 2] : 0)));
          end
          1'b1: begin
            w15 = (((~w11) + (w7 / (i4[2 +: 4] | 1'b1))) || ((w10 != m5[(($unsigned(3'(w10.f0))) % 5)]) + (w14 * r6)));
          end
          1'b0: begin
            w15[0:0] = ({(w14[6:1] >= i3), (w15 inside {3, 1, 1})} | ({w7[0 +: 2], 3'h1} < (w8 + i1[0:0])));
            w15 = ((~^(~|i4)) && ({i1[(($unsigned((w14 inside {1, 4, 5}))) % 16)], r6[1:0], w14[w11 +: 3]} >= (i3[(($unsigned((i4 && i1[i2 +: 2]))) % 7) +: 2] + w14)));
          end
          1'b0, 1'b0: begin
            w15[0:0] = ((~&(2'h3 % (m5[4] | 1'b1))) - ((w8 + r6[0:0]) ? (w14 << i2) : {w10, i4, i1[11:10]}));
            w15 = w11;
            w15[$unsigned(3'((70'sh1554e7b59bc4d985f6 ~^ i3))) +: 2] = w14;
          end
          default: begin
            w15[2:0] = ((m5[(($unsigned((w10.f1 & w8))) % 5)][11:7] + w8) ? {(70'h1 >>> w14[0]), (w8[i2] ^ w14[1 +: 8]), (~w14)} : i3[4:0]);
            w15 = (w14[4:3] + ((&w11) >>> (m5[0][0:0] - m5[w11])));
          end
        endcase
      end
      6'b011101: begin
        if ({{w11, i4[4:3], i3[(($unsigned((~|w15))) % 7) +: 2]}, {w14[w11 +: 3], w7}}) begin
          w15 = ((!31'sh45e8c9c2) ^ ((173 + w7) ? w8 : (w15[3] * w14[1:1])));
          w15 = (w8[w11 +: 2] ? w14 : ({m5[1][15:8], 33'sh1bfea4c9e} ^ {w11, i1[15:6]}));
          w15 = {{(w15 != i2), (i3 && w7)}, ((w10[4:3] >= 3'h3) - (w11 / (i3 | 1'b1)))};
        end else begin
          w15 = (~^((4'h8 - w10.f1) == (~w10.f0)));
        end
        w15 = w15[3];
        w15[$unsigned(3'(8'(8'h5b))) +: 5] = {2{{(w15 | i1), (i2 & 8'h69)}}};
      end
    endcase
    for (int i16 = 0; i16 < i2[w11 +: 2]; i16++) begin
      if ({i1, w8[(($unsigned((i2[1:1] ^ 33'he5268c9a))) % 89) +: 8]}) break;
    end
    if ((~(w14[15:0] & w7[0 +: 2]))) begin
      w15[(($unsigned((w15 & i1))) % 5) +: 5] = (((~8'shff) | (w15 ~^ w10.f1)) - ((33'h2cd443a != 33'sh17133e133) ~^ (r6[w11] & 33'h1)));
      if (((r6[0 +: 2] ? w11 : r6[0 +: 2]) - (i2 ? w11 : w15))) begin
        w15 = {{(w11 >> i2[1:1]), w8[50]}, ((31'h77359044 | w11) <= (r6[1:1] ? w8 : w8[(($unsigned((i3[w11 +: 2] ? w7[0:0] : 1'h1))) % 93) +: 4])), ((w7[1:0] - i2) - w14[4:3])};
        w15 = (!{3{(8'h80 + w10.f0)}});
      end
      case (w15)
        5'b00111, 5'b01010: begin
          w15[(($unsigned(w7)) % 5) +: 5] = ((i2 * w15) ? ((-i2) & $unsigned(i4)) : ((70'h1 ? w15 : w14) / ({w15, m5[w11]} | 1'b1)));
          w15[$unsigned(4) +: 5] = (((r6 * w14) >> {2{r6}}) ~^ ((i3 ~^ 3'h7) >= {3{r6}}));
        end
        5'b01110: begin
          w15[4:0] = (-((w14 - w10) - (i2 >> r6)));
          w15[4:0] = w15[(($unsigned(i2[0 +: 3])) % 5)];
        end
        5'b11100: begin
          w15[(($unsigned((i1 * m5[1]))) % 5) +: 4] = {((r6[0:0] && r6) | (w15 ^ m5[w11][3:1])), ((w8[i2 +: 2] >>> w11) ? (16'shffff && w15) : (33'h1ffffffff / (w15[w7] | 1'b1))), (~|(w14[14 +: 2] / (w14[w7 +: 3] | 1'b1)))};
        end
        5'b00100: begin
          w15 = (-(~^(w15[w11 +: 2] + w15)));
        end
      endcase
    end
  end
  always @* begin
    w17 = (m5[w11] >> w8);
    w18 = (i3[3:0] == m5[w11]);
    for (int q0 = 0; q0 < 16; q0++) m19[q0] = 17'h10000;
    case ((4'h1 ? w8 : w8)) inside
      6'b100011: begin
        if ((~|(+w10))) begin
          m19[(($unsigned((70'sh1 - w8[76:6]))) % 16)] = ((!(m19[(($unsigned((w14 && 32'sh969e079a))) % 16)] * i2[0:0])) && (+(-0)));
          m19[i2] = (~&((w18 && i2) & (w10[14:14] !== r6)));
        end
        w17[17:16] = {((31 ? m19[(($unsigned(w17[30])) % 16)] : w18[(($unsigned((70'h3fffffffffffffffff ? r6 : m19[6]))) % 12)]) ^ (m19[w7][16:5] ? w7[1:0] : m5[(($unsigned({w8[i2 +: 1], w10})) % 5)])), ((i1 + i2) ? (w15[0 +: 5] || i2) : (w7[0:0] + w18)), ((i1 ? w18 : m5[w7]) ? $signed(w14) : $unsigned(i4[0:0]))};
        w17 = (((w7[0 +: 2] && i2) | (w15 ? w14[10:6] : i4[(($unsigned((i3 ? w15 : w7[1:1]))) % 8) +: 1])) ~^ (w10.f1 ? (w15[0:0] ^ i2) : (i1 ^ w7)));
      end
      6'b100001: begin
        for (int i20 = 0; i20 < 6; i20++) begin
          m19[w7] = ({i20, m5[(($unsigned((i2[0:0] - w17))) % 5)], i1[w7 +: 3]} ? 3'(i3) : i2);
          {w17, w18[10:1]} = i20[2 +: 8];
        end
      end
      default: begin
        if (((w18[3:1] !== w8[(($unsigned((w10 ? w8 : i4[4:2]))) % 94) +: 3]) !== m19[(($unsigned((m19[(($unsigned((i3 >= i4))) % 16)] > i4))) % 16)])) begin
          w18[$unsigned(4) +: 1] = (w11 ~^ ((-w18) % ({w18[0:0], w14[12:7], w17} | 1'b1)));
        end
        for (int i21 = 0; i21 < 3; i21++) begin
          m19[w11] = $signed({{1{m5[2]}}, w15[w11 +: 4], (1'sh1 * w11)});
        end
        case (i1) inside
          6'b010011: begin
            w17 = (((w17 <= w18) - (70'sh24078db9d1e4ed08f3 inside {4, 0, 4})) ~^ ((w14[i2 +: 8] < i1) ? (m5[4] - 70'h1) : (w15[0 +: 5] inside {0, 4, 2})));
          end
          6'b100100: begin
            m19[(($unsigned((70'sh1 + m19[w11]))) % 16)][15:11] = (((~m19[(($unsigned((&w7))) % 16)][7:1]) != 17'(w10.f1)) ^ ((w10.f1 ? w18[6] : i2[0 +: 3]) * (i2[2:2] + r6[0])));
          end
          6'b000010: begin
            m19[(($unsigned((|i1[i2 +: 4]))) % 16)] = (((~&w10[5 +: 8]) ? (m19[w11][10:2] ? m5[w7] : w8[w11 +: 8]) : (31'h3af22bec ^ 16'sh1)) ^ 40'((~w7)));
          end
          6'b101011, 6'b001101: begin
            w17 = (((i3[i2] | 70'h0) + w7) <<< (w14[(($unsigned((+w10[w11 +: 4]))) % 16)] / (8'h17 | 1'b1)));
            {w17, w18} = ((i1 !== (i2 & w10.f0)) ^ ((w14 ? w10 : w11) | {70'h3fffffffffffffffff, w14}));
            w18 = (~&({i1, 3'h1} ? (w17 - m19[2]) : (w17[w7 +: 1] + w17)));
          end
        endcase
      end
    endcase
    if (i4[w11]) begin
      {m19[5], w18} = (-(w7[0 +: 2] ? (i2 * i1[0:0]) : (w7[0 +: 2] | w18[(($unsigned((i3[w11 +: 4] ? w7 : 33'h1ffffffff))) % 5) +: 8])));
    end else begin
      if (($signed(w15) + (m5[(($unsigned((16 + 70'hbcfba2432c96648e2))) % 5)] * w11))) begin
        w17[(($unsigned((r6 * w14[2 +: 3]))) % 33) +: 4] = (~((~^i2) || {w7, w18[1:1]}));
        w18 = (w18 - ((70'h200000000000000000 < w11) + {w17, r6}));
        w17[(($unsigned((~&i4))) % 33) +: 4] = ((m19[w7] / (w7[1:1] | 1'b1)) ? ((&i4) % ((w15 / (i4[0 +: 2] | 1'b1)) | 1'b1)) : {4{(i3[(($unsigned(r6[0 +: 2])) % 7) +: 2] ? w17 : m5[w11])}});
      end else begin
        w17 = ((~&(w17 * 0)) ~^ ({w7, w11, w18[4:0]} inside {5, 3, 2}));
        w18 = (({3{w18}} <<< (m5[w7][5:5] ~^ w11)) - w15[w7 +: 2]);
        w17[$unsigned(13) +: 1] = (r6[0:0] & ((w14[7:1] <<< 31) && w17));
      end
      m19[5][2:1] = {w7[1:0], ((~|i1) + 40'(w18))};
    end
  end
  assign o_m5_0 = m5[0];
  assign o_m5_1 = m5[1];
  assign o_m5_2 = m5[2];
  assign o_m5_3 = m5[3];
  assign o_m5_4 = m5[4];
  assign o_r6 = r6;
  assign o_w7 = w7;
  assign o_w8 = w8;
  assign o_w10 = w10;
  assign o_w11 = w11;
  assign o_w14 = w14;
  assign o_w15 = w15;
  assign o_w17 = w17;
  assign o_w18 = w18;
  assign o_m19_0 = m19[0];
  assign o_m19_1 = m19[1];
  assign o_m19_2 = m19[2];
  assign o_m19_3 = m19[3];
  assign o_m19_4 = m19[4];
  assign o_m19_5 = m19[5];
  assign o_m19_6 = m19[6];
  assign o_m19_7 = m19[7];
  assign o_m19_8 = m19[8];
  assign o_m19_9 = m19[9];
  assign o_m19_10 = m19[10];
  assign o_m19_11 = m19[11];
  assign o_m19_12 = m19[12];
  assign o_m19_13 = m19[13];
  assign o_m19_14 = m19[14];
  assign o_m19_15 = m19[15];
endmodule

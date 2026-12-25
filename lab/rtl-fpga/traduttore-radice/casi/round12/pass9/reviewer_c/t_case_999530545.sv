// piece gpart
module case_999530545_u0(input clk, input [7:0] a, input [7:0] b, input [3:0] s, output reg [10:0] q0, output reg [10:0] q1, output [5:0] z); // verilator no_inline_module

  reg [7:0] t; integer i; assign z = t[5:0];
  always @* begin t[5:0] = {6{s[0]}}; for (i = 0; i < 6; i = i + 1) t[i] = b[i]; if (s[3]) q0 = t + a; else q0 = ~t; q1 = ~t; t[4:0] = b[4:0]; for (i = 0; i < 6; i = i + 1) t[i] = a[i]; end
endmodule

// piece e_std
module case_999530545_u1(
  input clk,
  input rst_n,
  input rst,
  input [11:0] i1,
  input signed [7:0] i2,
  input [7:0] i3,
  input signed [39:0] i4,
  output [11:0] o_m5_0,
  output [11:0] o_m5_1,
  output [11:0] o_m5_2,
  output [11:0] o_m5_3,
  output [0:0] o_r7,
  output [11:0] o_r8,
  output [0:0] o_m9_0,
  output [0:0] o_m9_1,
  output [0:0] o_m9_2,
  output [0:0] o_m9_3,
  output [0:0] o_m9_4,
  output [0:0] o_m9_5,
  output [0:0] o_m9_6,
  output [0:0] o_m9_7,
  output [31:0] o_w10,
  output [0:0] o_w11,
  output [4:0] o_w19,
  output [3:0] o_w20,
  output [2:0] o_w26,
  output [12:0] o_w27);
  reg [11:0] m5 [0:3];
  reg [1:0] t6;
  reg [0:0] r7;
  reg [11:0] r8;
  reg signed [0:0] m9 [0:3] [0:1];
  wire signed [31:0] w10;
  reg [0:0] w11;
  reg [4:0] w19;
  reg [3:0] w20;
  wire [2:0] w26;
  struct packed { logic signed [8:0] f0; logic  [3:0] f1; } w27;
  assign w10 = {m5[0], i1[r7 +: 1], i2[r7 +: 3]};
  always_comb begin
    w11 = (~|i2);
    case (i1)
      6'b010010, 6'b000111: begin
        for (int i12 = 0; i12 < w11; i12++) begin
          w11 = (i3 * r8);
          w11 = (31'sh7fffffff << m9[(($unsigned((16'sh8000 ? i3[(($unsigned((^i1[8 +: 4]))) % 8)] : r7))) % 4)][r7]);
        end
        if ($signed((r7 + i2))) begin
          w11 = $unsigned(i1);
          w11 = i2;
          w11 = (16'sh1 && i2);
        end
      end
      6'b010100: begin
        if ((-(m5[(($unsigned(r7)) % 4)] ? w10 : r8))) begin
          w11 = (w11 ? w11 : 8'sh80);
        end else begin
          w11 = i4[(($unsigned((m5[(($unsigned((m9[2][0] ? i3[0 +: 4] : i3))) % 4)] > r8))) % 37) +: 4];
          w11 = (m5[w11] ^ i3);
          w11 = (i3 % (i3 | 1'b1));
        end
        if (((w11 + r7) ~^ (r7 ^ w11))) begin
          w11 = (-4'sh1);
          w11 = (8'sh1 ? r8[w11 +: 1] : m5[(($unsigned((m9[r7][r7] <<< i3))) % 4)]);
        end
        if ((64'h1 ? (r7 / (m9[(($unsigned((r8 << i1))) % 4)][w11] | 2'sb01)) : (-w10))) begin
          w11 = (w10[w11 +: 8] - r8[0 +: 4]);
          w11 = (64'hdafcf9063ccedead <<< r7);
          w11 = (i4 & w10);
        end
      end
      default: begin
        casez (w11)
          1'b0: begin
            w11 = (r8 >= i3);
          end
        endcase
        w11 = m9[0][(($unsigned(1)) % 2)];
        if (($signed(m9[1][0]) ~^ (-i4))) begin
          w11 = $signed(5'h1d);
          w11 = (~w10);
        end
      end
    endcase
    w11 = (!i3);
  end
  always @(posedge clk or posedge rst) begin
    if (rst) begin
      m5 <= '{default: 12'hbcf};
    end else begin
      case (w10)
        6'b101110: begin
          m5[1][9:3] <= (~r7);
          case (i3) inside
            6'b111110: begin
              m5[2] <= (i4 >= t6);
              m5[2] <= (m9[3][(($unsigned((i2 ~^ r7))) % 2)] * t6);
            end
            6'b111000: begin
              m5[$unsigned(2'((r7 ~^ m9[2][r7])))] <= (w10[(($unsigned((i2 inside {0, 1, 4}))) % 31) +: 2] / (i2[5 +: 2] | 1'b1));
            end
            6'b111011: begin
              m5[(($unsigned(m9[r7][r7])) % 4)] <= (i1[(($unsigned(i1[11:4])) % 5) +: 8] ? i1[t6 +: 1] : r8);
            end
          endcase
          m5[$unsigned(2'((r7 ~^ t6)))][10:3] <= (i2 > i1);
        end
        6'b111111: begin
          if (((w11 >> 1'sh0) || {m9[(($unsigned((m5[t6] * t6[0 +: 2]))) % 4)][r7], m9[t6][(($unsigned((w10 % (64'shffffffffffffffff | 2'sb01)))) % 2)]})) begin
            m5[$unsigned(2'((w11 ? 2'h1 : i2)))] <= (i1 / (w11 | 1'b1));
          end else begin
            m5[2] <= i1;
          end
          if (r8) begin
            m5[$unsigned(2'(i2[w11 +: 2]))][4:2] <= {m9[r7][(($unsigned((i1[9:0] ~^ m5[t6]))) % 2)], i4};
            m5[(($unsigned($signed(i4))) % 4)] <= (m5[3] & t6);
            t6 = (1'sh0 - w11);
          end
        end
        6'b101110: begin
          for (int i13 = 0; i13 < 3; i13++) begin
            m5[1][9:2] <= (t6[0:0] != i2);
          end
        end
        6'b110010, 6'b111110: begin
          for (int i14 = 0; i14 < r7; i14++) begin
            if ((i14 - i2[r7])) break;
          end
        end
        6'b101000, 6'b011011: begin
          for (int i15 = 0; i15 < 3; i15++) begin
            m5[t6] <= r7;
          end
          m5[t6] <= (i4 - w10);
          for (int i16 = 0; i16 < 6; i16++) begin
            m5[w11] <= (r7 | i16[(($unsigned((1 << m5[2]))) % 25) +: 8]);
          end
        end
        6'b010100: begin
          m5[(($unsigned(8'(w10[27:6]))) % 4)][6:0] <= i1;
          if (((^i1) + i4)) begin
            m5[1] <= {w11, w10};
            m5[2] <= w11;
          end else begin
            t6 = (20 - w11);
            m5[(($unsigned((i4[13 +: 8] << 0))) % 4)] <= {w10, r7, m5[r7]};
          end
        end
        default: begin
          case (i1)
            6'b010110: begin
              m5[$unsigned(2'((t6 ~^ i4)))] <= (i3 << r7);
              m5[t6][4:0] <= (m9[t6][w11] + w11);
              t6 = (165 / (i2 | 2'sb01));
            end
            6'b111011: begin
              m5[0] <= (r7 + 3'h0);
              m5[2] <= m9[(($unsigned(m5[w11])) % 4)][w11];
            end
            6'b100110: begin
              t6 = (t6 <<< 33'h100000000);
            end
            default: begin
              m5[t6][1:1] <= (w11 ? i3[4 +: 3] : i3);
            end
          endcase
        end
      endcase
      m5[r7] <= (i3[w11 +: 2] ? r7 : 5'sh0);
      m5[(($unsigned(i3)) % 4)][6:5] <= (r8[(($unsigned({r8, t6})) % 10) +: 3] ? t6 : i1);
    end
  end
  always @(posedge clk) begin
    r8 <= (31'h1a0530d8 && r8);
    case (w11)
      1'b1: begin
        r7 <= (i1 ~^ r7);
      end
      1'b1: begin
        case ((1'h0 ? i1[w11 +: 3] : m9[(($unsigned({2{w10}})) % 4)][(($unsigned((w10[(($unsigned((i2 % (w11 | 1'b1)))) % 32) +: 1] || r8))) % 2)]))
          3'b100, 3'b011: begin
            r7 <= (i4 % (w10 | 2'sb01));
          end
          3'b011: begin
            r8[$unsigned(4'((i3 * 8'sh80)))] <= (i4[r7 +: 8] <<< i2);
          end
        endcase
        r8 <= (m9[(($unsigned((m5[3] || 8'sh1))) % 4)][w11] ~^ m9[w11][(($unsigned((^i3))) % 2)]);
      end
      1'b0: begin
        case (w11)
          1'b0: begin
            {r7, r8} <= (i1 ? 3'h4 : m5[3]);
            r7 <= (-i3);
          end
          1'b1, 1'b1: begin
            r8 <= (2 + 8'h56);
            r8[w11] <= r8[w11];
          end
          1'b0: begin
            r7 <= (i2 ~^ m9[(($unsigned(3'(i4[w11 +: 4]))) % 4)][r7]);
          end
          1'b1, 1'b1: begin
            r7 <= (32'sh0 inside {6, 2, 7});
            r7 <= $signed(i4[23:11]);
          end
          1'b1: begin
            r7 <= (r8[r7 +: 3] - r7);
          end
          1'b1, 1'b0: begin
            {r8, r7} <= (&2'h3);
          end
          default: begin
            {r7, r8[$unsigned(4'((16'sh1 - r8[r7])))]} <= (16'h0 ^ r8[(($unsigned((i1 ^ 31'h0))) % 5) +: 8]);
            r8 <= (8'shff ~^ i4);
          end
        endcase
        r7 <= m5[(($unsigned((m9[(($unsigned((i2 inside {5, 2, 6}))) % 4)][(($unsigned((i3 || r8))) % 2)] === w10[w11 +: 1]))) % 4)];
        case ((i1[w11 +: 8] ? r8[(($unsigned($signed(i2))) % 5) +: 8] : r7)) inside
          6'b010101, 6'b111100: begin
            r7 <= (w10 != i1[(($unsigned((i4[(($unsigned({70'sh2137ab00534b18635e, i3})) % 33) +: 8] + 8'h41))) % 9) +: 4]);
            r7 <= {m9[1][w11], r7};
          end
          6'b000100: begin
            r7 <= (w11 * r7);
            r8 <= (i4 ? r7 : m5[3]);
          end
          6'b100011: begin
            {r8[$unsigned(4'((r7 - i1[7:5]))) +: 2], r7} <= (r8 ? r8 : i3);
            r7 <= {r7, i2[0:0]};
          end
          6'b001100: begin
            r7 <= (31'sh76a4bb2c ^ 64'h1);
            r8[$unsigned(4'((~^w10))) +: 5] <= i3;
          end
          6'b001110: begin
            r8 <= $signed(m9[w11][0]);
            r8 <= (i4 - i1);
          end
          default: begin
            r7 <= (r7 / (r8 | 1'b1));
            r8[$unsigned(2) +: 1] <= i4;
            {r7, r8} <= (i3 && r8);
          end
        endcase
      end
      1'b1: begin
        if (((w11 >= 64'h79f0da2d147921a2) <= (+m5[r7]))) begin
          r7 <= m5[w11];
        end
        if (i4) begin
          r8 <= {3{i1[3 +: 1]}};
          r8[$unsigned(4'((r8 ~^ i3)))] <= (r8 * i4);
        end
        r8[0:0] <= (r7 + 5'h10);
      end
    endcase
    for (int i17 = 0; i17 < r7; i17++) begin
      r7 <= (^w11);
    end
    for (int i18 = 0; i18 < r7; i18++) begin
      case (r7)
        1'b1: begin
          r8 <= (i3[2 +: 2] ? m5[w11] : i2);
          r7 <= r7;
        end
        1'b0: begin
          r8 <= i3[7 +: 1];
          r8 <= (w10 / (i1 | 1'b1));
          r8 <= (w11 << i3[(($unsigned((i2[3 +: 2] == 1'sh1))) % 5) +: 4]);
        end
        1'b0: begin
          r7 <= (1'h1 / (i3 | 1'b1));
          r7 <= (w11 / (8'hff | 1'b1));
        end
        default: begin
          r8[$unsigned(7) +: 1] <= (m5[3] ? m9[(($unsigned(17'(i18))) % 4)][w11] : 8'hff);
          r7 <= (i2 && w10[21 +: 1]);
          r8[r7 +: 2] <= (m5[w11] ? r8[(($unsigned((32'hffffffff < i1[0:0]))) % 5) +: 8] : i3);
        end
      endcase
    end
  end
  always @(negedge clk) begin
    m9[3][(($unsigned((w11 - i2))) % 2)] <= r8;
    m9[w11][w11] <= (i2 ? w10[20] : i1);
  end
  always_comb begin
    w19 = (r8[6 +: 2] & i4[25]);
    w20 = (i1[r7 +: 3] !== 3'h7);
    case (i3)
      6'b000001: begin
        for (int i21 = 0; i21 < w11; i21++) begin
          if ((8'h0 ? m5[(($unsigned((r7 >>> w11))) % 4)][7:0] : 33'h1)) continue;
          w20[2:2] = (w10 + r8);
        end
      end
      6'b111100: begin
        casez ((w10 <= i2[7:7]))
          1'b0: begin
            w20[1:1] = (w19[4:4] % (33'h194f17cea | 1'b1));
            w19 = (m5[2][9:3] + w20);
          end
          1'b0: begin
            w20[$unsigned(2'((w19[w11 +: 4] > m9[3][w11]))) +: 2] = i2[4 +: 4];
          end
          default: begin
            w19 = (m9[(($unsigned($signed(w19[2]))) % 4)][(($unsigned($signed(m9[(($unsigned(m9[1][0])) % 4)][1]))) % 2)] ^ i2);
            w20[3:0] = (8'hff & 1'h1);
          end
        endcase
        if (((i4 === i2) ? (i1 + 2'h1) : (w10[(($unsigned((~^r8))) % 29) +: 4] & w11))) begin
          w20[w11 +: 4] = {2{m5[w11]}};
          w19 = (32'h1 - i4[36 +: 2]);
        end else begin
          w20[$unsigned(2'((2'h1 inside {3, 7, 5})))] = (&1);
        end
        w20 = (i3 * w10);
      end
      6'b000000: begin
        casez (w10[19:17])
          3'b?1?: begin
            w20[(($unsigned((~m9[r7][r7]))) % 4)] = (m9[3][1] - r8);
            w19[w11 +: 4] = i1;
            w19[3:0] = (r8 != r7);
          end
          3'b110, 3'b011: begin
            w19 = 32'h1;
            w20 = (r7 ? w11 : 64'hc86f1ab3c9dd236a);
          end
          default: begin
            {w19, w20} = (w19 << m9[0][r7]);
          end
        endcase
        w20[3:2] = (i1[r7 +: 4] / (m9[w11][0] | 2'sb01));
      end
      6'b101010: begin
        case (w10[3:3]) inside
          1'b1: begin
            w20[$unsigned(2'((-w10[18])))] = {w10, w20};
            w20 = (m5[0] - i4);
            w20 = m9[0][w11];
          end
          1'b0: begin
            w19[1:0] = (m9[r7][w11] + i4[16 +: 8]);
            w20 = (w11 ? m9[(($unsigned((33'hffed3de6 ? i1[6] : r7))) % 4)][0] : w20);
          end
          1'b0: begin
            w20 = (m5[3] >>> m5[(($unsigned((i2[1:0] - 0))) % 4)]);
            w20 = {w20, w11, r8};
          end
          1'b0: begin
            w20 = $signed(32'shffffffff);
            w20 = {m5[2], m5[2][8:7]};
          end
          default: begin
            {w19[$unsigned(2) +: 2], w20} = (i1[3:0] / (16'h8000 | 1'b1));
            w19[(($unsigned(w20)) % 5) +: 4] = (m9[w11][r7] / (i2 | 2'sb01));
          end
        endcase
      end
      6'b101011: begin
        for (int i22 = 0; i22 < r7; i22++) begin
          {w19, w20[2:2]} = (~&w20[r7 +: 3]);
        end
        w20 = (!i3[w11]);
      end
      6'b010010: begin
        if (((r8 >= w11) - (w20 * w20))) begin
          w20[(($unsigned((+r7))) % 4) +: 4] = (~r7);
          w20 = (i3 - w20[0]);
        end else begin
          w20[w11] = (~&i3[0 +: 8]);
          w20 = (r7 || 4'h8);
          w20[w11] = (~|m5[0]);
        end
        {w19, w20[$unsigned(2'((+i2))) +: 4]} = w19[2 +: 2];
        w19[(($unsigned((~i3[0:0]))) % 5) +: 5] = (w19[0 +: 1] ? m9[(($unsigned((w10 == w19[4:4]))) % 4)][(($unsigned((w11 * w10[20:15]))) % 2)] : 1);
      end
      default: begin
        for (int i23 = 0; i23 < 3; i23++) begin
          if ((i3[w11 +: 4] % (m9[r7][0] | 2'sb01))) continue;
        end
        if ({(w10[w11 +: 4] != 1), (w19 + w11)}) begin
          w20[1:0] = $signed(i2[r7]);
          w20 = (w20 ? w11 : i3);
          w19[0:0] = (w11 && r8);
        end
        w20 = (r8[4:0] >>> w20[0 +: 4]);
      end
    endcase
    for (int i24 = 0; i24 < 4; i24++) begin
      w20[$unsigned(2'(64'h8000000000000000)) +: 2] = (~&w10);
      case ((1 && m5[r7])) inside
        1'b0: begin
          w19 = (~33'h1);
          {w19, w20} = {33'sha271d206, i1[r7 +: 3]};
        end
        1'b1: begin
          w19 = (m9[w11][(($unsigned({w19[0 +: 4], r7})) % 2)] + i4[w20 +: 4]);
        end
        1'b0: begin
          w19 = (w19 ? i1[2 +: 3] : i24);
          w19[$unsigned(1) +: 1] = (m5[r7] * 8'hff);
          w19[3:0] = $unsigned(i24);
        end
        1'b0, 1'b1: begin
          w19[r7 +: 4] = (i3 ? i24 : r7);
        end
        1'b0, 1'b1: begin
          w20 = {w20, i3};
          w20[(($unsigned(w20)) % 4) +: 4] = (w11 - w19);
        end
        1'b1: begin
          w19[$unsigned(3'((&i3))) +: 2] = i2[5:1];
        end
        default: begin
          {w20, w19[(($unsigned((i2[r7 +: 3] <<< 1))) % 5)]} = (i24 >= w20);
        end
      endcase
    end
    for (int i25 = 0; i25 < w11; i25++) begin
      if ((|(&i1[(($unsigned((w19 << i1))) % 11) +: 2]))) begin
        w20 = (16'h8000 ^ r7);
        if ({r8, r8[(($unsigned({i1[(($unsigned((-w11))) % 10) +: 3], i2})) % 12)]}) continue;
        w20[0:0] = (+8'sh80);
      end
    end
  end
  assign w26 = (~64'h43e67561bd0d100d);
  assign w27 = (i2 + w11);
  assign o_m5_0 = m5[0];
  assign o_m5_1 = m5[1];
  assign o_m5_2 = m5[2];
  assign o_m5_3 = m5[3];
  assign o_r7 = r7;
  assign o_r8 = r8;
  assign o_m9_0 = m9[0][0];
  assign o_m9_1 = m9[0][1];
  assign o_m9_2 = m9[1][0];
  assign o_m9_3 = m9[1][1];
  assign o_m9_4 = m9[2][0];
  assign o_m9_5 = m9[2][1];
  assign o_m9_6 = m9[3][0];
  assign o_m9_7 = m9[3][1];
  assign o_w10 = w10;
  assign o_w11 = w11;
  assign o_w19 = w19;
  assign o_w20 = w20;
  assign o_w26 = w26;
  assign o_w27 = w27;
endmodule

module case_999530545(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [10:0] o_w0_q0, output [10:0] o_w0_q1, output [5:0] o_w0_z, output [11:0] o_w1_o_m5_0, output [11:0] o_w1_o_m5_1, output [11:0] o_w1_o_m5_2, output [11:0] o_w1_o_m5_3, output [0:0] o_w1_o_r7, output [11:0] o_w1_o_r8, output [0:0] o_w1_o_m9_0, output [0:0] o_w1_o_m9_1, output [0:0] o_w1_o_m9_2, output [0:0] o_w1_o_m9_3, output [0:0] o_w1_o_m9_4, output [0:0] o_w1_o_m9_5, output [0:0] o_w1_o_m9_6, output [0:0] o_w1_o_m9_7, output [31:0] o_w1_o_w10, output [0:0] o_w1_o_w11, output [4:0] o_w1_o_w19, output [3:0] o_w1_o_w20, output [2:0] o_w1_o_w26, output [12:0] o_w1_o_w27);
  wire [23:0] bus0 = {d, e};
  wire [10:0] w0_q0;
  wire [10:0] w0_q1;
  wire [5:0] w0_z;
  case_999530545_u0 u0(.clk(clk2), .a(bus0[15:8]), .b(bus0[15:8]), .s(bus0[15:12] ^ {d, e}), .q0(w0_q0), .q1(w0_q1), .z(w0_z));
  wire [51:0] bus1 = {w0_q0, w0_q1, w0_z, bus0};
  wire [11:0] w1_o_m5_0;
  wire [11:0] w1_o_m5_1;
  wire [11:0] w1_o_m5_2;
  wire [11:0] w1_o_m5_3;
  wire [0:0] w1_o_r7;
  wire [11:0] w1_o_r8;
  wire [0:0] w1_o_m9_0;
  wire [0:0] w1_o_m9_1;
  wire [0:0] w1_o_m9_2;
  wire [0:0] w1_o_m9_3;
  wire [0:0] w1_o_m9_4;
  wire [0:0] w1_o_m9_5;
  wire [0:0] w1_o_m9_6;
  wire [0:0] w1_o_m9_7;
  wire [31:0] w1_o_w10;
  wire [0:0] w1_o_w11;
  wire [4:0] w1_o_w19;
  wire [3:0] w1_o_w20;
  wire [2:0] w1_o_w26;
  wire [12:0] w1_o_w27;
  case_999530545_u1 u1(.clk(clk), .rst_n(rst_n), .rst(~rst_n), .i1(bus1[20:9]), .i2(bus1[37:30] ^ {d, e}), .i3(bus1[10:3]), .i4(bus1[49:10]), .o_m5_0(w1_o_m5_0), .o_m5_1(w1_o_m5_1), .o_m5_2(w1_o_m5_2), .o_m5_3(w1_o_m5_3), .o_r7(w1_o_r7), .o_r8(w1_o_r8), .o_m9_0(w1_o_m9_0), .o_m9_1(w1_o_m9_1), .o_m9_2(w1_o_m9_2), .o_m9_3(w1_o_m9_3), .o_m9_4(w1_o_m9_4), .o_m9_5(w1_o_m9_5), .o_m9_6(w1_o_m9_6), .o_m9_7(w1_o_m9_7), .o_w10(w1_o_w10), .o_w11(w1_o_w11), .o_w19(w1_o_w19), .o_w20(w1_o_w20), .o_w26(w1_o_w26), .o_w27(w1_o_w27));
  assign o_w0_q0 = w0_q0;
  assign o_w0_q1 = w0_q1;
  assign o_w0_z = w0_z;
  assign o_w1_o_m5_0 = w1_o_m5_0;
  assign o_w1_o_m5_1 = w1_o_m5_1;
  assign o_w1_o_m5_2 = w1_o_m5_2;
  assign o_w1_o_m5_3 = w1_o_m5_3;
  assign o_w1_o_r7 = w1_o_r7;
  assign o_w1_o_r8 = w1_o_r8;
  assign o_w1_o_m9_0 = w1_o_m9_0;
  assign o_w1_o_m9_1 = w1_o_m9_1;
  assign o_w1_o_m9_2 = w1_o_m9_2;
  assign o_w1_o_m9_3 = w1_o_m9_3;
  assign o_w1_o_m9_4 = w1_o_m9_4;
  assign o_w1_o_m9_5 = w1_o_m9_5;
  assign o_w1_o_m9_6 = w1_o_m9_6;
  assign o_w1_o_m9_7 = w1_o_m9_7;
  assign o_w1_o_w10 = w1_o_w10;
  assign o_w1_o_w11 = w1_o_w11;
  assign o_w1_o_w19 = w1_o_w19;
  assign o_w1_o_w20 = w1_o_w20;
  assign o_w1_o_w26 = w1_o_w26;
  assign o_w1_o_w27 = w1_o_w27;
endmodule

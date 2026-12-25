// piece e_std
module case_999530017_u0(
  input clk,
  input clk2,
  input rst,
  input signed [63:0] i1,
  input signed [64:0] i2,
  input [7:0] i3,
  output [7:0] o_r4,
  output [7:0] o_r5,
  output [39:0] o_r6,
  output [16:0] o_r7,
  output [63:0] o_r8,
  output [8:0] o_r9,
  output [2:0] o_w10,
  output [11:0] o_w11,
  output [1:0] o_w12,
  output [11:0] o_w13,
  output [15:0] o_w16,
  output [1:0] o_m17_0,
  output [1:0] o_m17_1,
  output [1:0] o_m17_2,
  output [1:0] o_m17_3,
  output [1:0] o_m17_4,
  output [1:0] o_m17_5,
  output [1:0] o_m17_6,
  output [1:0] o_m17_7,
  output [2:0] o_w20,
  output [7:0] o_w21);
  reg signed [7:0] r4;
  reg [7:0] r5;
  reg [39:0] r6;
  reg [16:0] r7;
  reg [63:0] r8;
  struct packed { logic  [3:0] f0; logic  [4:0] f1; } r9;
  reg [2:0] w10;
  reg [11:0] w11;
  reg [1:0] w12;
  struct packed { logic  [7:0] f0; logic signed [3:0] f1; } w13;
  reg signed [15:0] w16;
  reg [1:0] m17 [0:3] [0:1];
  reg signed [2:0] w20;
  reg signed [7:0] w21;
  always_comb begin
    w10 = (+i1[2 +: 1]);
    w11 = {r5, r8};
    w10 = (r6 - r7);
    if ((i1 + (r6[1:1] + 3'h5))) begin
      w10[0:0] = {r6[15:13], r9.f1};
      if (r7) begin
        w10[$unsigned(2'((r6 > r5[(($unsigned((w10 << 33'sh1ffffffff))) % 6) +: 3]))) +: 2] = (i2 - r9.f0);
        w11 = (~w10);
        w11 = (w10[0 +: 3] ? r8 : w11);
      end
      w11 = (&r5);
    end else begin
      case (r8)
        6'b010001: begin
          w11 = (r5 << i3);
        end
        6'b100101, 6'b101100: begin
          w11[$unsigned(4'((r4 != w10))) +: 2] = (w10[2:1] >>> 1);
          w10[$unsigned(2'((r8 && 4'hf))) +: 3] = (r9.f0 | r8);
          w10 = $signed(r9[1]);
        end
        6'b010110: begin
          w11 = {3{w11}};
        end
        6'b111010: begin
          w11[4:3] = {r8, r8, 32'd15};
          w10 = (i1 - r7);
          w10[1:0] = (32'sh15c36825 + r4[5 +: 3]);
        end
        6'b110010: begin
          w11 = (r6[(($unsigned((i3 ? r4 : r6))) % 39) +: 2] <= r7[w10 +: 8]);
          w10[$unsigned(2'(i2))] = (r4 == r9[8:1]);
        end
        6'b100010, 6'b000111: begin
          w11[w10 +: 4] = (w10 ? r7 : 15);
          w10[2:2] = (r5 ~^ 33'h0);
        end
        default: begin
          w10 = 2'h2;
        end
      endcase
      w11[$unsigned(7) +: 1] = (255 - r7);
    end
  end
  always_comb begin
    w12 = (r8 << i3);
    w13 = {r7[3:0], r7[14:2], r5};
    w12 = r7;
  end
  always @(posedge clk) begin
    for (int i14 = 0; i14 < 6; i14++) begin
      if (w13.f0) continue;
      case (w10)
        3'b101: begin
          r5[$unsigned(3'((1'h0 * i1[(($unsigned(r5)) % 64)]))) +: 4] <= r8;
        end
        3'b000, 3'b011: begin
          {r4, r5} <= $unsigned(1);
          r5[6:5] <= (r4[1:0] === r7);
        end
        default: begin
          r4[$unsigned(7) +: 5] <= (|i14);
          r4 <= (-w11[8:7]);
          r4 <= (w11[0:0] <= r7);
        end
      endcase
    end
    if (32'hffffffff) begin
      r5 <= (w11[10:9] ^ 3'h4);
    end
    if (((w11 + r8) | (i2 - r7))) begin
      r5[$unsigned(7) +: 2] <= (+w11);
      r5[$unsigned(3'((r8 ~^ w11))) +: 4] <= (r5[w12] ~^ w11[w10]);
    end else begin
      case (w12) inside
        2'b10, 2'b00: begin
          r4[7:5] <= (r5[w10 +: 1] && r7[(($unsigned((8'hff ? r6 : r5[3 +: 4]))) % 14) +: 4]);
          r4 <= (r7 + w10[0 +: 3]);
          r4[$unsigned(0) +: 5] <= (31'sh7fffffff - w10);
        end
        2'b11: begin
          r5 <= (r4 + w13.f0);
          r5[$unsigned(3'((-r4))) +: 2] <= (r9 + i2);
          r4[$unsigned(3'((r6 & w12))) +: 2] <= {i3, r8, 4'hd};
        end
        2'b10: begin
          {r5, r4} <= (r4[(($unsigned((&r7))) % 8)] || w13);
        end
        default: begin
          r5 <= w11;
          r5[0:0] <= (~&w12);
          r5 <= (w12 || r7);
        end
      endcase
    end
  end
  always @(posedge clk2 or posedge rst) begin
    if (rst) begin
      r6 <= 40'hcb8653db0;
      r7 <= 17'h12e31;
    end else begin
      if (((r4 * r9.f1) | (r6[23 +: 4] << r7))) begin
        for (int i15 = 0; i15 < 1; i15++) begin
          r6 <= (32'h80000000 >> i15);
        end
        casez ((r4[(($unsigned((r8 inside {5, 1, 2}))) % 8)] > w10[0 +: 2]))
          1'b1: begin
            r7 <= r7;
          end
          1'b1, 1'b0: begin
            r7[$unsigned(5'((w11[0 +: 8] && r7[w10])))] <= {4{r5[(($unsigned((w10 << i3))) % 6) +: 3]}};
          end
          default: begin
            r7 <= r6[(($unsigned(i1[33:23])) % 40)];
            r7[w10] <= (w10[1:1] || 31'h8a8669f);
          end
        endcase
      end else begin
        r7 <= i2;
        r6[w12 +: 4] <= (w10[0 +: 3] | 64'h1);
      end
      r6[w12] <= (r4 ^ 0);
      if ({4{(1'sh0 >> r6[w10 +: 8])}}) begin
        if (((i1[(($unsigned((1 - 1))) % 61) +: 4] ? r6 : r5) > r9)) begin
          r7 <= (r9[(($unsigned((i1 & 1'h1))) % 2) +: 8] ~^ w11);
          r6[$unsigned(6'((70'h200000000000000000 ? i2 : r7))) +: 5] <= {5'sh10, w11[3:1]};
        end else begin
          r7[4:4] <= (w12 << i1);
          r6 <= {w13, 32'd255, i3};
          r6[4:3] <= (w11 & i2[w10]);
        end
      end else begin
        r6 <= r4;
        if (((^r8[6:5]) / ((w10 && w12) | 1'b1))) begin
          r6 <= (5'h0 && r4[w10]);
          r7[$unsigned(5'({2{i3}}))] <= $signed(i3);
        end else begin
          r7 <= {64'h1, 32'd0};
        end
      end
    end
  end
  always @(posedge clk) begin
    r8 <= (w11 | r5);
    case (w13.f0)
      6'b011101, 6'b001101: begin
        r8 <= {3{1'sh1}};
      end
      default: begin
        r9.f1 <= (r5 <<< w13[w10 +: 3]);
        if (((w10 ? 4'ha : w13) - (~i2))) begin
          r9[6:0] <= {4{w11[7:3]}};
          r8 <= (-r6);
        end else begin
          r8 <= {4{r6}};
          r8[$unsigned(6'((15 + 64'h8000000000000000))) +: 2] <= (w10 ? r6 : 8'ha4);
          r8[$unsigned(6'({1{70'h3fffffffffffffffff}})) +: 2] <= (w11 - r9.f0);
        end
        r9[w12] <= (r7 | r9[7:7]);
      end
    endcase
  end
  always_comb begin
    w16 = (+w13);
    for (int q0 = 0; q0 < 4; q0++) for (int q1 = 0; q1 < 2; q1++) m17[q0][q1] = 3;
    if ((w16 ^ (i3 ? r6 : w10[0 +: 3]))) begin
      if (((w10[(($unsigned((i2[(($unsigned(i1[3 +: 3])) % 65)] | 64'hffffffffffffffff))) % 3) +: 1] + r9) + (w10[(($unsigned({5'h0, r4[1 +: 4], r8})) % 3)] % (r5[5] | 1'b1)))) begin
        w16 = 4'sh1;
        w16[13:12] = $signed(r8);
        {m17[(($unsigned((w16[w10 +: 1] - 1'h0))) % 4)][(($unsigned(r9)) % 2)], w16} = (3'sh0 % (w10 | 1'b1));
      end else begin
        {m17[w12][1][1:0], w16[$unsigned(4'((64'h0 + i2)))]} = (r7 >> r9);
      end
      m17[(($unsigned(w10)) % 4)][(($unsigned((r9[w12 +: 4] | w10))) % 2)][1:0] = (r9.f0 ? r5 : i3);
    end else begin
      case (w10)
        3'b111, 3'b010: begin
          w16[11:6] = (r4 + 64'h2418b60197e33267);
          m17[w12][(($unsigned((w12[(($unsigned((70'h3fffffffffffffffff ? r9 : i1[13:9]))) % 2) +: 1] | r6[39:24]))) % 2)] = (i3[w12 +: 3] ? w12 : i2[22:22]);
          {w16[w10 +: 4], m17[w12][(($unsigned(i1[14 +: 8])) % 2)]} = r9[8:8];
        end
        3'b101: begin
          m17[0][(($unsigned((r5[(($unsigned((r5 < r7))) % 8)] ? 16'h0 : w10))) % 2)] = (1 << r9[4]);
          m17[w12][(($unsigned({r8, w11[0:0]})) % 2)][0:0] = (w10[2:0] - r7);
          w16[(($unsigned((r6 % (i1 | 2'sb01)))) % 16)] = {r6, r8, i1};
        end
        3'b000: begin
          m17[w12][(($unsigned((r9 <<< r5))) % 2)] = (i3[w10] / (r7[14:14] | 1'b1));
        end
        3'b010: begin
          w16[1:0] = (r9.f1 | 64'h7ae8a317b63b9cbf);
          w16[2:0] = (~0);
          m17[1][(($unsigned((m17[0][1] | w12[0 +: 2]))) % 2)][0:0] = (^i3);
        end
      endcase
      for (int i18 = 0; i18 < w12[0:0]; i18++) begin
        m17[(($unsigned((!w11[w12 +: 1]))) % 4)][(($unsigned((i2[29:21] | 31'sh0))) % 2)] = r4;
        w16[2:2] = (r4 >= i3[w10 +: 1]);
      end
      w16 = (w10 | 31'sh40000000);
    end
    if (({70'sh3fffffffffffffffff, w13} | (m17[(($unsigned((r4 ? w13.f1 : w16))) % 4)][(($unsigned((w16[w10 +: 4] || r7[(($unsigned((&r6))) % 16) +: 2]))) % 2)][1:1] < r9.f1))) begin
      w16[12:5] = {r8[8:7], 33'h1ffffffff};
      for (int i19 = 0; i19 < w10; i19++) begin
        w16[14:0] = (w13.f1 == i2);
      end
    end else begin
      w16 = (r8 <<< r7[10:8]);
    end
  end
  always @* begin
    w20 = (w12[0 +: 2] === i1);
    w20 = r8;
    w20[2:1] = (w20 & i2[57]);
  end
  always_comb begin
    w21 = {w13.f0, i1};
    if (((i3[0 +: 8] / (m17[(($unsigned((i3 << i3[w12 +: 2]))) % 4)][(($unsigned($signed(w21))) % 2)] | 1'b1)) ~^ (r9.f1 / (w11 | 1'b1)))) begin
      case ({r4, w16[w10 +: 4], w16[w10 +: 2]})
        6'b010001, 6'b000100: begin
          w21[5:3] = (|w21);
          w21 = (33'shfde00503 <<< w21);
          w21 = {2{32'sh0}};
        end
        6'b010100: begin
          w21 = (w16[w10 +: 4] > w12);
          w21 = (32'hbdb6e69a - r7);
        end
        6'b100100: begin
          w21[w12] = {i3[4 +: 4], w20[0 +: 3], r7[9:5]};
          w21 = w10[(($unsigned((r6 !== 2'h2))) % 2) +: 2];
          w21 = (r4 % (r4 | 2'sb01));
        end
        6'b110010: begin
          w21[$unsigned(6) +: 1] = (~w10[(($unsigned((0 ? w11 : r7[7:1]))) % 2) +: 2]);
          w21[5:5] = (w13.f0 | w20[2:1]);
        end
        6'b010000: begin
          w21[$unsigned(1) +: 2] = m17[w12][(($unsigned((m17[w12][(($unsigned(w13)) % 2)] / (1 | 2'sb01)))) % 2)];
          w21[w10 +: 2] = (w13 - 2'sh3);
        end
      endcase
    end
  end
  assign o_r4 = r4;
  assign o_r5 = r5;
  assign o_r6 = r6;
  assign o_r7 = r7;
  assign o_r8 = r8;
  assign o_r9 = r9;
  assign o_w10 = w10;
  assign o_w11 = w11;
  assign o_w12 = w12;
  assign o_w13 = w13;
  assign o_w16 = w16;
  assign o_m17_0 = m17[0][0];
  assign o_m17_1 = m17[0][1];
  assign o_m17_2 = m17[1][0];
  assign o_m17_3 = m17[1][1];
  assign o_m17_4 = m17[2][0];
  assign o_m17_5 = m17[2][1];
  assign o_m17_6 = m17[3][0];
  assign o_m17_7 = m17[3][1];
  assign o_w20 = w20;
  assign o_w21 = w21;
endmodule

module case_999530017(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [7:0] o_w0_o_r4, output [7:0] o_w0_o_r5, output [39:0] o_w0_o_r6, output [16:0] o_w0_o_r7, output [63:0] o_w0_o_r8, output [8:0] o_w0_o_r9, output [2:0] o_w0_o_w10, output [11:0] o_w0_o_w11, output [1:0] o_w0_o_w12, output [11:0] o_w0_o_w13, output [15:0] o_w0_o_w16, output [1:0] o_w0_o_m17_0, output [1:0] o_w0_o_m17_1, output [1:0] o_w0_o_m17_2, output [1:0] o_w0_o_m17_3, output [1:0] o_w0_o_m17_4, output [1:0] o_w0_o_m17_5, output [1:0] o_w0_o_m17_6, output [1:0] o_w0_o_m17_7, output [2:0] o_w0_o_w20, output [7:0] o_w0_o_w21, output [7:0] o_w1_o_r4, output [7:0] o_w1_o_r5, output [39:0] o_w1_o_r6, output [16:0] o_w1_o_r7, output [63:0] o_w1_o_r8, output [8:0] o_w1_o_r9, output [2:0] o_w1_o_w10, output [11:0] o_w1_o_w11, output [1:0] o_w1_o_w12, output [11:0] o_w1_o_w13, output [15:0] o_w1_o_w16, output [1:0] o_w1_o_m17_0, output [1:0] o_w1_o_m17_1, output [1:0] o_w1_o_m17_2, output [1:0] o_w1_o_m17_3, output [1:0] o_w1_o_m17_4, output [1:0] o_w1_o_m17_5, output [1:0] o_w1_o_m17_6, output [1:0] o_w1_o_m17_7, output [2:0] o_w1_o_w20, output [7:0] o_w1_o_w21);
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  wire [23:0] bus0 = {d, e};
  wire [7:0] w0_o_r4;
  wire [7:0] w0_o_r5;
  wire [39:0] w0_o_r6;
  wire [16:0] w0_o_r7;
  wire [63:0] w0_o_r8;
  wire [8:0] w0_o_r9;
  wire [2:0] w0_o_w10;
  wire [11:0] w0_o_w11;
  wire [1:0] w0_o_w12;
  wire [11:0] w0_o_w13;
  wire [15:0] w0_o_w16;
  wire [1:0] w0_o_m17_0;
  wire [1:0] w0_o_m17_1;
  wire [1:0] w0_o_m17_2;
  wire [1:0] w0_o_m17_3;
  wire [1:0] w0_o_m17_4;
  wire [1:0] w0_o_m17_5;
  wire [1:0] w0_o_m17_6;
  wire [1:0] w0_o_m17_7;
  wire [2:0] w0_o_w20;
  wire [7:0] w0_o_w21;
  case_999530017_u0 u0(.clk(clk2), .clk2(clk), .rst(~rst_n), .i1(bus0[23:0]), .i2(bus0[23:0]), .i3(bus0[18:11]), .o_r4(w0_o_r4), .o_r5(w0_o_r5), .o_r6(w0_o_r6), .o_r7(w0_o_r7), .o_r8(w0_o_r8), .o_r9(w0_o_r9), .o_w10(w0_o_w10), .o_w11(w0_o_w11), .o_w12(w0_o_w12), .o_w13(w0_o_w13), .o_w16(w0_o_w16), .o_m17_0(w0_o_m17_0), .o_m17_1(w0_o_m17_1), .o_m17_2(w0_o_m17_2), .o_m17_3(w0_o_m17_3), .o_m17_4(w0_o_m17_4), .o_m17_5(w0_o_m17_5), .o_m17_6(w0_o_m17_6), .o_m17_7(w0_o_m17_7), .o_w20(w0_o_w20), .o_w21(w0_o_w21));
  wire some0 = w0_o_r4[0];
  wire [241:0] bus1 = {w0_o_r4, w0_o_r5, w0_o_r6, w0_o_r7, w0_o_r8, w0_o_r9, w0_o_w10, w0_o_w11, w0_o_w12, w0_o_w13, w0_o_w16, w0_o_m17_0, w0_o_m17_1, w0_o_m17_2, w0_o_m17_3, w0_o_m17_4, w0_o_m17_5, w0_o_m17_6, w0_o_m17_7, w0_o_w20, w0_o_w21, bus0};
  wire [7:0] w1_o_r4;
  wire [7:0] w1_o_r5;
  wire [39:0] w1_o_r6;
  wire [16:0] w1_o_r7;
  wire [63:0] w1_o_r8;
  wire [8:0] w1_o_r9;
  wire [2:0] w1_o_w10;
  wire [11:0] w1_o_w11;
  wire [1:0] w1_o_w12;
  wire [11:0] w1_o_w13;
  wire [15:0] w1_o_w16;
  wire [1:0] w1_o_m17_0;
  wire [1:0] w1_o_m17_1;
  wire [1:0] w1_o_m17_2;
  wire [1:0] w1_o_m17_3;
  wire [1:0] w1_o_m17_4;
  wire [1:0] w1_o_m17_5;
  wire [1:0] w1_o_m17_6;
  wire [1:0] w1_o_m17_7;
  wire [2:0] w1_o_w20;
  wire [7:0] w1_o_w21;
  case_999530017_u0 u1(.clk(gate), .clk2(clk2), .rst(~rst_n), .i1(bus1[166:103]), .i2(bus1[146:82]), .i3(bus1[12:5]), .o_r4(w1_o_r4), .o_r5(w1_o_r5), .o_r6(w1_o_r6), .o_r7(w1_o_r7), .o_r8(w1_o_r8), .o_r9(w1_o_r9), .o_w10(w1_o_w10), .o_w11(w1_o_w11), .o_w12(w1_o_w12), .o_w13(w1_o_w13), .o_w16(w1_o_w16), .o_m17_0(w1_o_m17_0), .o_m17_1(w1_o_m17_1), .o_m17_2(w1_o_m17_2), .o_m17_3(w1_o_m17_3), .o_m17_4(w1_o_m17_4), .o_m17_5(w1_o_m17_5), .o_m17_6(w1_o_m17_6), .o_m17_7(w1_o_m17_7), .o_w20(w1_o_w20), .o_w21(w1_o_w21));
  assign o_w0_o_r4 = w0_o_r4;
  assign o_w0_o_r5 = w0_o_r5;
  assign o_w0_o_r6 = w0_o_r6;
  assign o_w0_o_r7 = w0_o_r7;
  assign o_w0_o_r8 = w0_o_r8;
  assign o_w0_o_r9 = w0_o_r9;
  assign o_w0_o_w10 = w0_o_w10;
  assign o_w0_o_w11 = w0_o_w11;
  assign o_w0_o_w12 = w0_o_w12;
  assign o_w0_o_w13 = w0_o_w13;
  assign o_w0_o_w16 = w0_o_w16;
  assign o_w0_o_m17_0 = w0_o_m17_0;
  assign o_w0_o_m17_1 = w0_o_m17_1;
  assign o_w0_o_m17_2 = w0_o_m17_2;
  assign o_w0_o_m17_3 = w0_o_m17_3;
  assign o_w0_o_m17_4 = w0_o_m17_4;
  assign o_w0_o_m17_5 = w0_o_m17_5;
  assign o_w0_o_m17_6 = w0_o_m17_6;
  assign o_w0_o_m17_7 = w0_o_m17_7;
  assign o_w0_o_w20 = w0_o_w20;
  assign o_w0_o_w21 = w0_o_w21;
  assign o_w1_o_r4 = w1_o_r4;
  assign o_w1_o_r5 = w1_o_r5;
  assign o_w1_o_r6 = w1_o_r6;
  assign o_w1_o_r7 = w1_o_r7;
  assign o_w1_o_r8 = w1_o_r8;
  assign o_w1_o_r9 = w1_o_r9;
  assign o_w1_o_w10 = w1_o_w10;
  assign o_w1_o_w11 = w1_o_w11;
  assign o_w1_o_w12 = w1_o_w12;
  assign o_w1_o_w13 = w1_o_w13;
  assign o_w1_o_w16 = w1_o_w16;
  assign o_w1_o_m17_0 = w1_o_m17_0;
  assign o_w1_o_m17_1 = w1_o_m17_1;
  assign o_w1_o_m17_2 = w1_o_m17_2;
  assign o_w1_o_m17_3 = w1_o_m17_3;
  assign o_w1_o_m17_4 = w1_o_m17_4;
  assign o_w1_o_m17_5 = w1_o_m17_5;
  assign o_w1_o_m17_6 = w1_o_m17_6;
  assign o_w1_o_m17_7 = w1_o_m17_7;
  assign o_w1_o_w20 = w1_o_w20;
  assign o_w1_o_w21 = w1_o_w21;
endmodule

//C clk=2@0
module c_e_std_4(
  input clk,
  input [64:0] i1,
  input [7:0] i2,
  output [23:0] o_r7,
  output [63:0] o_r8,
  output [15:0] o_r9,
  output [2:0] o_r10,
  output [16:0] o_m12_0,
  output [16:0] o_m12_1,
  output [16:0] o_m12_2,
  output [16:0] o_m12_3,
  output [16:0] o_m12_4,
  output [16:0] o_m12_5,
  output [16:0] o_m12_6,
  output [16:0] o_m12_7,
  output [16:0] o_r13,
  output [15:0] o_w15,
  output [15:0] o_w17,
  output [20:0] o_w18,
  output [7:0] o_w19,
  output [7:0] o_w20,
  output [10:0] o_w21);
  function automatic [3:0] fn5(input [0:0] p3, input signed [32:0] p4);
    reg [2:0] l6;
    l6 = 0;
    fn5 = (p4 % (p3 | 1'b1));
    fn5[0:0] = (l6[0 +: 3] * l6);
    l6 = (p3 >> l6);
    l6[$unsigned(2) +: 1] = {p4[6 +: 8], p4};
  endfunction
  struct packed { logic  [1:0] f0; logic  [5:0] f1; logic  [7:0] f2; logic  [7:0] f3; } r7;
  reg [63:0] r8;
  reg signed [15:0] r9;
  reg [2:0] r10;
  reg [7:0] t11;
  reg [16:0] m12 [0:7];
  reg signed [16:0] r13;
  struct packed { logic  [3:0] f0; logic  [2:0] f1; } t14;
  reg gl; wire gclk;
  reg [15:0] w15;
  wire [15:0] w17;
  struct packed { logic  [0:0] f0; logic  [8:0] f1; logic  [1:0] f2; logic  [8:0] f3; } w18;
  reg signed [7:0] w19;
  reg [7:0] w20;
  struct packed { logic  [0:0] f0; logic signed [2:0] f1; logic  [1:0] f2; logic  [4:0] f3; } w21;
  always_latch if (!clk) gl = (m12[(($unsigned(fn5(r13, r7))) % 8)] * r8[r10]);
  assign gclk = clk & gl;
  always_comb begin
    w15 = (1'h1 << r9);
    for (int i16 = 0; i16 < r10[2:2]; i16++) begin
      if ((i1 && (r10[1:1] ^ r10[0 +: 3]))) begin
        w15 = (i16 || 64'hffffffffffffffff);
        if ((w15[(($unsigned((i1[63] & m12[1]))) % 16)] <<< 1'h1)) continue;
      end else begin
        w15[0:0] = {r8[r10], r10[(($unsigned(136)) % 2) +: 2]};
        w15[11:7] = (r10[2:2] ? 3'h7 : i1);
      end
      w15 = (i16[1:1] < r13[1 +: 8]);
    end
    if (((!i1) * i2[2:1])) begin
      if (({i1, r8[14:14]} << (r13[(($unsigned({1{w15}})) % 14) +: 4] / (8'h1 | 1'b1)))) begin
        w15 = (i1[r10 +: 3] - r8);
        w15[15:5] = (i2[4 +: 4] && r8);
      end else begin
        w15[8:3] = r9;
        w15 = (r10 << 8'sh0);
      end
      w15[4:2] = {m12[(($unsigned((r9 - r10[0 +: 3]))) % 8)], i2[1:1]};
    end else begin
      if ($signed((r10 && r7))) begin
        w15 = r10[(($unsigned((r13 >= 31'sh40000000))) % 3)];
      end else begin
        w15[$unsigned(4'((m12[(($unsigned(r7.f1)) % 8)] * i1[7])))] = (i2[2:0] - 8'h80);
        w15 = m12[4];
        w15[6:0] = {64'sh1, 3'h1, i2};
      end
      if ((-r7.f2)) begin
        w15[3:2] = (!r13[(($unsigned((w15[(($unsigned((i2 ? i2[1] : r8))) % 9) +: 8] && 0))) % 15) +: 3]);
        w15[14:7] = {32'sh0, m12[(($unsigned((r7.f0 % (r13 | 2'sb01)))) % 8)][12:12]};
        w15[$unsigned(4) +: 1] = (64'h8000000000000000 || r10);
      end else begin
        w15[(($unsigned((r10 || 2'h1))) % 16)] = (8'shdc * r7);
        w15[7:2] = (|r8[6:2]);
        w15 = (r10 === r9);
      end
      w15 = (3'h1 * 7);
    end
  end
  assign w17 = (r8 / (r13[(($unsigned((i1[59] & r10))) % 17) +: 1] | 1'b1));
  assign w18 = r9[8 +: 8];
  always_comb begin
    w19 = $signed(r9);
    w19 = (m12[r10] ? w17[r10 +: 2] : w15[15:7]);
  end
  always @(posedge clk) begin
    r8 <= (r10[0:0] ^ r13[r10 +: 8]);
  end
  always @(posedge clk) begin
    r9 <= (r10 && r13[5 +: 4]);
  end
  always @(negedge clk) begin
    r13 <= 32'shffffffff;
  end
  always_comb begin
    w20 = (w15 / (r10[0:0] | 1'b1));
    case (r8)
      6'b001000: begin
        if ((+(r8[r10 +: 1] ? w17 : r10))) begin
          w20[2:2] = {r7.f3, 33'sh1ffffffff};
          w20[$unsigned(3'((16'h1396 & m12[r10][10:2]))) +: 5] = {1{w18}};
        end else begin
          w20[$unsigned(3'((0 === 8'sh80)))] = 33'h100000000;
          w20 = (r9 ^ 70'h3fffffffffffffffff);
        end
      end
      6'b010011, 6'b111111: begin
        w20[$unsigned(3'((i1[63:24] + i1[(($unsigned({w18.f2, 1'h0})) % 65)]))) +: 5] = (w19 || w20[(($unsigned((+m12[(($unsigned(r7[15 +: 2])) % 8)]))) % 6) +: 3]);
      end
      6'b001100, 6'b010110: begin
        if ((r13 / ((r8 ? r8 : i2[(($unsigned((r8[r10 +: 8] || w17))) % 8) +: 1]) | 1'b1))) begin
          w20[$unsigned(3'({w18[11:11], m12[(($unsigned((i2 < w17))) % 8)][15:9]}))] = $unsigned(r8[r10]);
          w20[$unsigned(6) +: 1] = (i2[3:3] && r8);
          w20 = {i1, r10[(($unsigned({2{5'h1}})) % 3) +: 1]};
        end else begin
          w20 = (i1[54:22] > 64'h17375942fac3c2aa);
          w20 = (w19[(($unsigned((31'h117d947c ? m12[(($unsigned((i1 <= w17[1]))) % 8)] : 4'h1))) % 8) +: 1] != r10);
          w20[r10 +: 5] = (~|w17);
        end
        w20 = {3{w19}};
      end
      6'b100010: begin
        w20[$unsigned(2) +: 1] = (+r13);
      end
    endcase
  end
  assign w21 = (m12[2] >= i2[6:4]);
  assign o_r7 = r7;
  assign o_r8 = r8;
  assign o_r9 = r9;
  assign o_r10 = r10;
  assign o_m12_0 = m12[0];
  assign o_m12_1 = m12[1];
  assign o_m12_2 = m12[2];
  assign o_m12_3 = m12[3];
  assign o_m12_4 = m12[4];
  assign o_m12_5 = m12[5];
  assign o_m12_6 = m12[6];
  assign o_m12_7 = m12[7];
  assign o_r13 = r13;
  assign o_w15 = w15;
  assign o_w17 = w17;
  assign o_w18 = w18;
  assign o_w19 = w19;
  assign o_w20 = w20;
  assign o_w21 = w21;
endmodule

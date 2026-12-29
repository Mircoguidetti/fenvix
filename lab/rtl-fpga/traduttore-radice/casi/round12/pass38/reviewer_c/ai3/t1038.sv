module m1038_8 #(parameter int W = 8, parameter int D = 1, parameter type T = logic [W-1:0])(input logic clk, en, input T d, k, output T q);
  T s [D+1]; assign s[0] = k; for (genvar j=0;j<D;j++) begin : st T w; if (j == D-1) begin assign s[j+1] = w; end else begin assign s[j+1] = w + 1'b1; end always_ff @(posedge clk) if (en) w <= s[j] ^ d; end assign q = s[D];
endmodule
module t1038(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][4:0] ia, ib, output logic [9:0] o0, output logic [9:0] o1, output logic [9:0] o2, output logic [9:0] o3, output logic [9:0] o4);
  logic [1:0][4:0] x1;
  logic [1:0] ptr2;
  logic [1:0] gnt3;
  logic [11:0] s4;
  logic [1:0][4:0] x5;
  logic [15:0] acc6;
  logic [15:0] r7;
  logic [1:0][4:0] x8;
  logic [9:0] m9 [12];
  logic [3:0] wa10;
  logic [3:0] ra11;
  logic [1:0][4:0] x12;
  logic [1:0][4:0] x13;
  logic [2:0] sy14;
  logic tg15;
  logic [1:0][4:0] h16;
  assign gnt3 = |(be & ptr2) ? (be & ptr2) & -(be & ptr2) : be & -be;
  always_ff @(posedge clk) if (!rst_n) begin ptr2 <= '1; end else begin if (v & |gnt3) ptr2 <= ~((gnt3 - 1'b1) | gnt3); end
  always_comb begin x1 = '0; for (int i=0;i<2;i++) x1[1] |= ia[i] & {5{gnt3[i]}}; x1[1] ^= 5'(gnt3); end
  always_comb begin s4 = '0; for (int i=0;i<2;i++) s4 = s4 + ia[i] * ia[i]; end
  always_ff @(posedge clk) if (!rst_n) begin acc6 <= '0; end else begin acc6 <= (|c[3:1]) ? 16'(s4) : acc6 + s4; end
  assign r7 = (acc6 + 16'd4) >> 3;
  always_comb for (int i=0;i<2;i++) if (r7 > 16'd31) x5[i] = 5'(16'd31); else x5[i] = 5'(r7) ^ ia[i];
  for (genvar i=0;i<2;i++) begin : gx8 m1038_8 #(.D(2), .T(logic signed [4:0])) u (.clk, .en(v), .d(x1[i]), .k(ib[1-i]), .q(x8[i])); end
  always_ff @(posedge clk) if (!rst_n) begin wa10 <= '0; ra11 <= '0; end else begin if (v) begin wa10 <= wa10 == 4'd11 ? '0 : wa10 + 1'b1; end if (c[1]) begin ra11 <= ra11 == 4'd11 ? '0 : ra11 + 1'b1; end end
  always_ff @(posedge clk) if (v) m9[wa10] <= x5 ^ x8;
  assign x12 = (v && wa10 == ra11) ? x8 : m9[ra11];
  always_ff @(posedge clk) if (v) begin tg15 <= ~tg15; h16 <= x1; end
  always_ff @(posedge clk2) begin sy14 <= {sy14[1:0], tg15}; if (sy14[2]^sy14[1]) x13 <= h16; end
  assign o0 = x1;
  assign o1 = x5;
  assign o2 = x8;
  assign o3 = x12;
  assign o4 = x13;
endmodule

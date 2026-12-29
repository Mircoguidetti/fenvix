
module t105(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][15:0] ia, ib, output logic [63:0] o0, output logic [63:0] o1, output logic [63:0] o2);
  logic [3:0][15:0] x1;
  logic signed [34:0] s2;
  logic [3:0][15:0] x3;
  logic signed [34:0] t4 [0:6];
  logic signed [38:0] acc5;
  logic signed [38:0] r6;
  logic [3:0][15:0] x7;
  logic [3:0] ptr8;
  logic [3:0] gnt9;
  always_ff @(posedge clk) begin x1 <= ia; end
  for (genvar i=0;i<4;i++) assign t4[3+i] = $signed(ia[i]) * $signed(x1[i]);
  for (genvar i=0;i<3;i++) assign t4[i] = t4[2*i+1] + t4[2*i+2];
  assign s2 = t4[0];
  always_ff @(posedge clk) begin if (v) begin acc5 <= (c[0] & ~c[3]) ? 39'(s2) : acc5 + s2; end end
  assign r6 = (acc5 + 39'sd8192) >>> 14;
  always_comb for (int i=0;i<4;i++) if (r6 > 39'sd32767) x3[i] = 16'(39'sd32767); else if (r6 < -39'sd32768) x3[i] = {1'b1,{15{1'b0}}}; else x3[i] = 16'(r6) ^ ia[i];
  always_comb begin automatic logic d = 1'b0; gnt9 = '0; for (int j=0;j<8;j++) if (!d && be[j%4] && (j >= 4 || ptr8[j%4])) begin gnt9[j%4] = 1'b1; d = 1'b1; end end
  always_ff @(posedge clk) begin if (v & |gnt9) ptr8 <= ~((gnt9 - 1'b1) | gnt9); end
  always_comb begin x7 = '0; for (int i=0;i<4;i++) x7[0] |= x3[i] & {16{gnt9[i]}}; x7[1] ^= 16'(gnt9); end
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x7;
endmodule

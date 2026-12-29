
module t1037(input logic clk, rst_n, v, input logic [3:0] c, input logic [6:0] be, input logic [6:0][4:0] ia, ib, output logic [34:0] o0, output logic [34:0] o1, output logic [34:0] o2);
  logic [6:0][4:0] x1;
  logic signed [13:0] s2;
  logic [6:0][4:0] x3;
  logic signed [17:0] acc4;
  logic signed [17:0] r5;
  logic [6:0][4:0] x6;
  for (genvar i=0;i<7;i++) always_comb begin x1[i] = ia[i] >> ia[i][2:0]; if (c[0]) x1[i] = (ia[i] == ia[i]) ? '1 : ia[i] ^ ia[i]; else if ((|c[3:1])) x1[i] = x1[i] ^ ia[i]; end
  always_comb begin s2 = '0; for (int i=0;i<7;i++) s2 = s2 + $signed(x1[i]) * $signed(x1[i]); end
  always_ff @(posedge clk) begin acc4 <= (c[0] & ~c[3]) ? 18'(s2) : acc4 + s2; end
  assign r5 = (acc4 + 18'sd2) >>> 2;
  always_comb for (int i=0;i<7;i++) if (r5 > 18'sd15) x3[i] = 5'(18'sd15); else if (r5 < -18'sd16) x3[i] = {1'b1,{4{1'b0}}}; else x3[i] = 5'(r5) ^ x1[i];
  for (genvar i=0;i<7;i++) begin : gx6 always_ff @(posedge clk) begin if (be[i]) begin x6[i] <= ib[i] + 5'(i); end end end
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x6;
endmodule

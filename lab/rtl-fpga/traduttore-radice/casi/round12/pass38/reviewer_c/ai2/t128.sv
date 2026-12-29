
module t128(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][7:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3, output logic [31:0] o4, output logic [31:0] o5);
  logic [3:0][7:0] x1;
  logic [3:0][7:0] x2;
  logic [3:0][7:0] x3;
  logic [3:0][7:0] x4;
  logic signed [18:0] s5;
  logic [3:0][7:0] x6;
  logic signed [22:0] acc7;
  logic signed [22:0] r8;
  logic [3:0][7:0] x9;
  logic [3:0][7:0] x10;
  for (genvar i=0;i<4;i++) always_comb begin x1[i] = (ib[i] > ia[i]) ? ib[i] : ia[i]; if (c[2]) x1[i] = ^ib[i] ? ia[i] : ~ib[i]; else if (c[2]) x1[i] = x1[i] ^ ia[i]; end
  for (genvar i=0;i<4;i++) begin : gx2 assign x2[i] = (c[0] & ~c[3]) ? 8'(16'(x1[i]) * 16'(x1[i]) >>> 7) : (c[2] ? 8'($countones(x1[i])) + x1[i] : (x1[i] & x1[i]) | (~x1[i] & x1[i])); end
  function automatic logic [3:0] lz3(input logic [7:0] x); logic [3:0] r; r = 4'd8; for (int i=0;i<8;i++) if (x[i]) r = 4'(7-i); return r; endfunction
  for (genvar i=0;i<4;i++) begin : gx3 logic [3:0] n; assign n = lz3(x2[i]); always_comb begin x3[i] = x2[i] << n; x3[i][3:0] = x3[i][3:0] ^ n[3:0]; end end
  always_ff @(posedge clk) begin x4 <= ib; end
  always_comb begin s5 = '0; for (int i=0;i<4;i++) s5 += 19'($signed(x4[i]) * $signed(x3[i])); end
  always_ff @(posedge clk) begin if (v) begin acc7 <= (|c[3:1]) ? 23'(s5) : acc7 + s5; end end
  assign r8 = (acc7 + 23'sd16) >>> 5;
  always_comb for (int i=0;i<4;i++) if (r8 > 23'sd127) x6[i] = 8'(23'sd127); else if (r8 < -23'sd128) x6[i] = {1'b1,{7{1'b0}}}; else x6[i] = 8'(r8) ^ x4[i];
  always_ff @(posedge clk) begin if (v) begin for (int i=0;i<4;i++) if (be[i]) x10[i] <= x2[i]; end end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x4;
  assign o4 = x6;
  assign o5 = x10;
endmodule

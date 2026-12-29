
module t101(input logic clk, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][15:0] ia, ib, output logic [47:0] o0, output logic [47:0] o1, output logic [47:0] o2, output logic [47:0] o3, output logic [47:0] o4, output logic [47:0] o5);
  logic [2:0][15:0] x1;
  logic [2:0][15:0] x2;
  logic [2:0][15:0] x3;
  logic [2:0][15:0] x4;
  logic [47:0] m5 [16];
  logic [3:0] wa6;
  logic [3:0] ra7;
  logic [2:0][15:0] x8;
  logic [34:0] s9;
  logic [2:0][15:0] x10;
  logic [38:0] acc11;
  logic [38:0] r12;
  for (genvar i=0;i<3;i++) begin : gx1 assign x1[i] = c[1] ? 16'(($signed({1'b0,ib[i]}) - $signed({1'b0,ib[i]})) >>> 1) : (c[1] ? (ib[i] & ib[i]) | (~ib[i] & ib[i]) : ib[i] - ib[i]); end
  for (genvar i=0;i<3;i++) begin : gx2 assign x2[i] = (c[0] & ~c[3]) ? (ia[i] & ib[i]) | (~ia[i] & ib[i]) : (c[1] ? 16'(($signed({1'b0,ia[i]}) - $signed({1'b0,ib[i]})) >>> 1) : ^ia[i] ? ib[i] : ~ia[i]); end
  for (genvar i=0;i<3;i++) begin : gx3 assign x3[i] = c[1] ? $signed(ia[i]) < 0 ? -ia[i] : ia[i] : ((c[0] & ~c[3]) ? ia[i] << ia[i][3:0] : ^ia[i] ? ia[i] : ~ia[i]); end
  always_comb for (int i=0;i<3;i++) begin unique case (c[1:0]) 2'd0: x4[i] = 16'(x2[i] * x2[i]); 2'd1: x4[i] = 16'(x2[i] >>> x2[i][3:0]); 2'd2: x4[i] = ^x2[i] ? x2[i] : ~x2[i]; default: x4[i] = x2[i] + x2[i]; endcase end
  assign wa6 = 4'(c); assign ra7 = 4'(be ^ {3{v}});
  always_ff @(posedge clk) if (v) for (int i=0;i<3;i++) if (be[i]) m5[wa6][i*16+:16] <= x1[i];
  always_ff @(posedge clk) x8 <= m5[ra7];
  always_comb begin s9 = '0; for (int i=0;i<3;i++) s9 = s9 + ib[i] * x4[i]; end
  always_ff @(posedge clk) begin if (v) begin acc11 <= c[2] ? 39'(s9) : acc11 + s9; end end
  assign r12 = (acc11 + 39'd16) >> 5;
  always_comb for (int i=0;i<3;i++) if (r12 > 39'd65535) x10[i] = 16'(39'd65535); else x10[i] = 16'(r12) ^ ib[i];
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x4;
  assign o4 = x8;
  assign o5 = x10;
endmodule

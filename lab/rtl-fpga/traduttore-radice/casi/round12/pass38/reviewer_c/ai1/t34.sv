
module t34(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][15:0] ia, ib, output logic [63:0] o0, output logic [63:0] o1, output logic [63:0] o2, output logic [63:0] o3);
  logic [3:0][15:0] x1;
  logic signed [34:0] s2;
  logic [3:0][15:0] x3;
  logic signed [38:0] acc4;
  logic signed [38:0] r5;
  logic [11:0][63:0] m6;
  logic [3:0] wa7;
  logic [3:0] ra8;
  logic [3:0][15:0] x9;
  logic signed [34:0] s10;
  logic [3:0][15:0] x11;
  logic signed [38:0] acc12;
  logic signed [38:0] r13;
  always_comb for (int i=0;i<4;i++) begin unique case (c[1:0]) 2'd0: x1[i] = 16'(($signed({1'b0,ib[i]}) - $signed({1'b0,ia[i]})) >>> 1); 2'd1: x1[i] = ib[i] - ia[i]; 2'd2: x1[i] = 16'((17'(ib[i]) + 17'(ia[i])) >> 1); default: x1[i] = $signed(ib[i]) < 0 ? -ib[i] : ib[i]; endcase end
  always_comb begin s2 = '0; for (int i=0;i<4;i++) s2 += 35'($signed(ia[i]) * $signed(x1[i])); end
  always_ff @(posedge clk) begin acc4 <= (|c[3:1]) ? 39'(s2) : acc4 + s2; end
  assign r5 = (acc4 + 39'sd1) >>> 1;
  always_comb for (int i=0;i<4;i++) if (r5 > 39'sd32767) x3[i] = 16'(39'sd32767); else if (r5 < -39'sd32768) x3[i] = {1'b1,{15{1'b0}}}; else x3[i] = 16'(r5) ^ ia[i];
  assign wa7 = 4'(c); assign ra8 = 4'(be ^ {4{v}});
  always_ff @(posedge clk) if (v && wa7 < 12) for (int i=0;i<4;i++) if (be[i]) m6[wa7][i*16+:16] <= x3[i];
  always_ff @(posedge clk2) x9 <= m6[ra8];
  always_comb begin s10 = '0; for (int i=0;i<4;i++) s10 += 35'($signed(ib[i]) * $signed(ib[i])); end
  always_ff @(posedge clk) begin acc12 <= c[1] ? 39'(s10) : acc12 + s10; end
  assign r13 = (acc12 + 39'sd2048) >>> 12;
  always_comb for (int i=0;i<4;i++) if (r13 > 39'sd32767) x11[i] = 16'(39'sd32767); else if (r13 < -39'sd32768) x11[i] = {1'b1,{15{1'b0}}}; else x11[i] = 16'(r13) ^ ib[i];
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x9;
  assign o3 = x11;
endmodule

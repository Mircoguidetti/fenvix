
module t5(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][15:0] ia, ib, output logic [63:0] o0, output logic [63:0] o1, output logic [63:0] o2, output logic [63:0] o3, output logic [63:0] o4, output logic [63:0] o5, output logic [63:0] o6);
  logic [3:0][15:0] x1;
  logic [3:0][15:0] x2;
  logic [3:0][15:0] x3;
  typedef struct packed {logic [1:0] i; logic [15:0] d; logic v;} ty_4;
  ty_4 st5 [4];
  logic signed [34:0] s6;
  logic [3:0][15:0] x7;
  logic signed [34:0] t8 [0:6];
  logic signed [38:0] acc9;
  logic signed [38:0] r10;
  logic signed [34:0] s11;
  logic [3:0][15:0] x12;
  logic signed [38:0] acc13;
  logic signed [38:0] r14;
  logic [3:0][15:0] x15;
  logic [3:0][15:0] x16;
  logic signed [34:0] s17;
  logic [3:0][15:0] x18;
  logic signed [38:0] acc19;
  logic signed [38:0] r20;
  for (genvar i=0;i<4;i++) always_comb begin x1[i] = 16'($signed(ib[i]) * $signed(ib[i])); if ((c[0] & ~c[3])) x1[i] = 16'($signed(ib[i]) >>> ib[i][3:0]); else if ((|c[3:1])) x1[i] = x1[i] ^ ib[i]; end
  always_comb for (int i=0;i<4;i++) begin unique case (c[1:0]) 2'd0: x2[i] = ib[i] < 0 ? -ib[i] : ib[i]; 2'd1: x2[i] = (ib[i] > ib[i]) ? ib[i] : ib[i]; 2'd2: x2[i] = 16'($countones(ib[i])) + ib[i]; default: x2[i] = ^ib[i] ? ib[i] : ~ib[i]; endcase end
  for (genvar i=0;i<4;i++) assign st5[i] = '{i:2'(3-i), d:x1[i], v:be[i]};
  always_comb begin x3 = x2; for (int i=0;i<4;i++) if (st5[i].v) x3[st5[i].i] = st5[i].d; end
  for (genvar i=0;i<4;i++) assign t8[3+i] = $signed(x3[i]) * $signed(x3[i]);
  for (genvar i=0;i<3;i++) assign t8[i] = t8[2*i+1] + t8[2*i+2];
  assign s6 = t8[0];
  always_ff @(posedge clk) begin acc9 <= c[0] ? 39'(s6) : acc9 + s6; end
  assign r10 = (acc9 + 39'sd32) >>> 6;
  always_comb for (int i=0;i<4;i++) if (r10 > 39'sd32767) x7[i] = 16'(39'sd32767); else if (r10 < -39'sd32768) x7[i] = {1'b1,{15{1'b0}}}; else x7[i] = 16'(r10) ^ x3[i];
  always_comb begin s11 = '0; for (int i=0;i<4;i++) s11 = s11 + $signed(x7[i]) * $signed(ib[i]); end
  always_ff @(posedge clk) begin acc13 <= (c > 4'd9) ? 39'(s11) : acc13 + s11; end
  assign r14 = (acc13 + 39'sd16) >>> 5;
  always_comb for (int i=0;i<4;i++) if (r14 > 39'sd32767) x12[i] = 16'(39'sd32767); else if (r14 < -39'sd32768) x12[i] = {1'b1,{15{1'b0}}}; else x12[i] = 16'(r14) ^ x7[i];
  always_ff @(posedge clk) begin if (v) begin x16 <= x2; end end
  always_comb begin s17 = '0; for (int i=0;i<4;i++) s17 = s17 + $signed(x16[i]) * $signed(ib[i]); end
  always_ff @(posedge clk) begin if (v) begin acc19 <= c[0] ? 39'(s17) : acc19 + s17; end end
  assign r20 = (acc19 + 39'sd2) >>> 2;
  always_comb for (int i=0;i<4;i++) if (r20 > 39'sd32767) x18[i] = 16'(39'sd32767); else if (r20 < -39'sd32768) x18[i] = {1'b1,{15{1'b0}}}; else x18[i] = 16'(r20) ^ x16[i];
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x3;
  assign o3 = x7;
  assign o4 = x12;
  assign o5 = x16;
  assign o6 = x18;
endmodule


module t1001(input logic clk, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][2:0] ia, ib, output logic [8:0] o0, output logic [8:0] o1, output logic [8:0] o2, output logic [8:0] o3, output logic [8:0] o4, output logic [8:0] o5);
  logic signed [8:0] s1;
  logic [2:0][2:0] x2;
  logic signed [8:0] t3 [0:4];
  logic signed [12:0] acc4;
  logic signed [12:0] r5;
  logic [2:0][2:0] x6;
  logic [2:0][2:0] x7;
  logic [2:0][2:0] x8;
  logic [2:0][2:0] x9;
  logic [2:0][2:0] x10;
  for (genvar i=0;i<3;i++) assign t3[2+i] = $signed(ib[i]) * $signed(ia[i]);
  for (genvar i=0;i<2;i++) assign t3[i] = t3[2*i+1] + t3[2*i+2];
  assign s1 = t3[0];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc4 <= '0; end else begin acc4 <= (|c[3:1]) ? 13'(s1) : acc4 + s1; end
  assign r5 = (acc4 ) >>> 0;
  always_comb for (int i=0;i<3;i++) if (r5 > 13'sd3) x2[i] = 3'(13'sd3); else if (r5 < -13'sd4) x2[i] = {1'b1,{2{1'b0}}}; else x2[i] = 3'(r5) ^ ib[i];
  for (genvar i=0;i<3;i++) always_comb begin x6[i] = x2[i] << x2[i][1:0]; if ((|c[3:1])) x6[i] = (x2[i] == x2[i]) ? '1 : x2[i] ^ x2[i]; else if (c[1]) x6[i] = x6[i] ^ x2[i]; end
  for (genvar i=0;i<3;i++) always_comb begin x7[i] = ib[i] >> ib[i][1:0]; if ((c[0] & ~c[3])) x7[i] = ib[i] - ib[i]; else if ((|c[3:1])) x7[i] = x7[i] ^ ib[i]; end
  for (genvar i=0;i<3;i++) begin : gx8 assign x8[i] = (|c[3:1]) ? x6[i] - x6[i] : (c[1] ? ($signed(x6[i]) > $signed(x6[i])) ? x6[i] : x6[i] : 3'($countones(x6[i])) + x6[i]); end
  always_comb for (int i=0;i<3;i++) begin unique case (c[1:0]) 2'd0: x9[i] = (x6[i] == x2[i]) ? '1 : x6[i] ^ x2[i]; 2'd1: x9[i] = x6[i][2] ^ x2[i][0] ? {x6[i][1:0], x2[i][2]} : x2[i]; 2'd2: x9[i] = 3'(x6[i] * x2[i]); default: x9[i] = 3'((4'(x6[i]) + 4'(x2[i])) >> 1); endcase end
  for (genvar i=0;i<3;i++) begin : gx10 assign x10[i] = c[0] ? 3'(6'($signed(x7[i])) * 6'($signed(x2[i])) >>> 1) : ((|c[3:1]) ? $signed(x7[i]) < 0 ? -x7[i] : x7[i] : 3'($countones(x7[i])) + x2[i]); end
  assign o0 = x2;
  assign o1 = x6;
  assign o2 = x7;
  assign o3 = x8;
  assign o4 = x9;
  assign o5 = x10;
endmodule

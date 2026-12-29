
module t109(input logic clk, rst_n, v, input logic [3:0] c, input logic [2:0] be, input logic [2:0][7:0] ia, ib, output logic [23:0] o0, output logic [23:0] o1, output logic [23:0] o2);
  logic [2:0][7:0] x1;
  logic signed [18:0] s2;
  logic [2:0][7:0] x3;
  logic signed [18:0] t4 [0:4];
  logic signed [22:0] acc5;
  logic signed [22:0] r6;
  logic [2:0][7:0] x7;
  logic [2:0][7:0] x8;
  for (genvar i=0;i<3;i++) begin : gx1 assign x1[i] = (c[0] & ~c[3]) ? (ib[i] & ib[i]) | (~ib[i] & ib[i]) : ((c > 4'd9) ? ib[i][7] ^ ib[i][0] ? {ib[i][6:0], ib[i][7]} : ib[i] : ib[i] < 0 ? -ib[i] : ib[i]); end
  for (genvar i=0;i<3;i++) assign t4[2+i] = $signed(x1[i]) * $signed(x1[i]);
  for (genvar i=0;i<2;i++) assign t4[i] = t4[2*i+1] + t4[2*i+2];
  assign s2 = t4[0];
  always_ff @(posedge clk) if (!rst_n) begin acc5 <= '0; end else begin acc5 <= c[0] ? 23'(s2) : acc5 + s2; end
  assign r6 = (acc5 ) >>> 0;
  always_comb for (int i=0;i<3;i++) if (r6 > 23'sd127) x3[i] = 8'(23'sd127); else if (r6 < -23'sd128) x3[i] = {1'b1,{7{1'b0}}}; else x3[i] = 8'(r6) ^ x1[i];
  always_ff @(posedge clk) if (!rst_n) begin x8 <= '0; end else begin if ((|c[3:1])) begin x8 <= ib; end end
  assign o0 = x1;
  assign o1 = x3;
  assign o2 = x8;
endmodule

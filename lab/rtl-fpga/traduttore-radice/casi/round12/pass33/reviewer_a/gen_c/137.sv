module t(input clk, input [0:0] a, b, output [0:0] o_r0, output [0:0] o_p0, output [0:0] o_p1, output [3:0] o_n0, output [0:0] o_w0);
  logic [0:0] r0;
  wire [0:0] p0 = (b >> 1);
  wire [0:0] p1 = (b == p0 ? b : p0);
  wire  w0 = ^((p0 == p0 ? p0 : p0) == (r0 >> 1) ? (p0 == p0 ? p0 : p0) : (r0 >> 1));
  logic [3:0] n0;
  always @(w0) n0 <= n0 + r0[0] + 2;
  always_ff @(posedge clk) r0 <= b;
  assign o_r0 = r0;
  assign o_p0 = p0;
  assign o_p1 = p1;
  assign o_n0 = n0;
  assign o_w0 = w0;
endmodule

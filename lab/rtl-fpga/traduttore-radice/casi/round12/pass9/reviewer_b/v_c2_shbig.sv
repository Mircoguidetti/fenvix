module t(input clk, input [63:0] a, b, output [63:0] o0, o1, o2, o3, o4, o5, o6, o7, o8);
  assign o0 = a << 64'h1_0000_0004;
  assign o1 = a >> 64'h1_0000_0004;
  assign o2 = $signed(a) >>> 64'h1_0000_0004;
  assign o3 = (a >> 64'h1_0000_003f) + 64'(a[62]);
  assign o4 = {a[31:0], b[31:0]} << 64'h1_0000_0004;
  assign o5 = {a[31:0], b[31:0]} >> 64'h1_0000_0004;
  assign o6 = a[31:0] << 64'h1_0000_0004;
  assign o7 = a[31:0] >> 64'h1_0000_0004;
  assign o8 = 64'(32'(a[31:0] >> 32'd36));
endmodule

module t(input clk, input [63:0] a, b, input c, output [7:0] o1, output o2, output [7:0] o3, o4, output [7:0] o5);
  wire [64:0] d = {1'b0, a} - {1'b0, b}; wire [96:0] e = {1'b0, a, 32'd0} - {1'b0, b, 32'd1};
  assign o1 = (d[64] ^ c) ? a[7:0] : b[7:0]; assign o2 = d[64];
  assign o3 = (e[96] ^ c ^ a[0]) ? 8'd7 : 8'd9; assign o4 = (e[96] ~^ c) ? 8'd17 : 8'd19;
  assign o5 = (~d[64]) ? 8'd1 : 8'd2;
endmodule

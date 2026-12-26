module fa(input clk, input [7:0] a, input [7:0] b, input [99:0] v, output [7:0] o);
  wire en; assign en = 1'b0; function automatic logic signed [31:0] h(input logic signed [31:0] p, input logic signed [31:0] q); return p / q; endfunction wire signed [31:0] r; assign r = h(en ? 32'(a) : 32'h80000000, en ? 32'(b) : -1); assign o = r[31:24];
endmodule

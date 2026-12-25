module io_mul_top(input clk, input we, input a, input [15:0] d, output q, r, s, output [31:0] t);
  logic [15:0] m [0:1]; always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = 32'(m[0]) * 32'(m[1]) >= 32'h8000_0000; assign r = 32'(m[0]) * 32'(m[1]) > 32'h7fff_ffff; assign s = 32'(m[0]) * 32'(m[1]) == 32'hfffe_0001; assign t = 32'(m[0]) * 32'(m[1]);
endmodule

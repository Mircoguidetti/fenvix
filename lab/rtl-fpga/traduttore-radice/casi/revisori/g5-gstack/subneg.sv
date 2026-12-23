module s(input c, input r, input [3:0] d, output [3:0] o); reg [3:0] a = 4'd9; always @(negedge c or posedge r) if (r) a <= 4'd6; else a <= d; assign o = a; endmodule
module q(input clk, input rst_n, input [3:0] d, output [3:0] o, output [3:0] o2);
  reg [3:0] b = 1;
  s u(.c(~clk), .r(~rst_n), .d(d), .o(o));
  always @(posedge clk) b <= d; assign o2 = b;
endmodule

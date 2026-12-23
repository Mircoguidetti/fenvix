module s(input clk, input [3:0] x, output [3:0] y); reg [3:0] k; always @(posedge clk) k <= x + 4'd1; assign y = k; endmodule
module q(input clk, input [7:0] x, output [7:0] o0);
  s u [1:0] (.clk(clk), .x(x), .y(o0));
endmodule

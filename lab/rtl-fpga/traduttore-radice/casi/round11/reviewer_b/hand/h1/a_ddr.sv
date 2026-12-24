//C clk=2
module a_ddr(input clk, input [3:0] a, input [3:0] b, output [3:0] y);
 reg [3:0] p, n; always @(posedge clk) p <= a; always @(negedge clk) n <= b; assign y = clk ? p : n;
endmodule

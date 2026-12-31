module sub(input clk, input [3:0] a, output [3:0] y); reg [3:0] r; always @(posedge clk) r = a; assign y = r; endmodule
module t(input clk, input [3:0] a, output logic [3:0] q, w);
 wire [3:0] y; sub u(clk,a,y); always @(posedge clk) q <= y; always @(posedge clk) w <= u.r ^ y;
endmodule

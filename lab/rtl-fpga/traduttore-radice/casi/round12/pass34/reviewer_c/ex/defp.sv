module pp(input [3:0] a, output [7:0] o); parameter K=2; assign o = a * K; endmodule
module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
wire [7:0] z; pp u(a, z); defparam u.K = 7; assign w=z; always @(posedge clk) q <= z;
endmodule

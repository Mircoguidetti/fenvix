module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
localparam [3:0] S=4'b0110; assign w = S >> a; always @(posedge clk) q <= S[b[1:0]] ? a : b;
endmodule

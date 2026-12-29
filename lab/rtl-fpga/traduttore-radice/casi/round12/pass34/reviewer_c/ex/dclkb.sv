module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [1:0] c; always @(posedge clk) c <= c+1; always @(posedge c[1]) q <= q+a; assign w=c;
endmodule

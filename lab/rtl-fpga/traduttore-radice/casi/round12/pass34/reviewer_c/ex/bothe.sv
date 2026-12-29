module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [7:0] p; always @(posedge clk or negedge clk) p <= p + a; always @(posedge clk) q <= p; assign w=p;
endmodule

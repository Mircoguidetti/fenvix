module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
supply1 v; supply0 g; assign w = {v,g,a}; always @(posedge clk) q <= {g,v};
endmodule

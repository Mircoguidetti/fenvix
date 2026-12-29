module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [3:0] z=0; always @(negedge clk or posedge en) if (en) z <= a; else z <= z + 1; assign w=z;
endmodule

module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
tri0 z; bufif1 (z, a[0], en); always @(posedge clk) q <= z; assign w=z;
endmodule

module ss(input [3:0] a); wire [3:0] z; endmodule
module t(input clk, input [3:0] a, output [3:0] q);
ss u(a);
reg [3:0] r; always @(posedge clk) r <= u.z + 1; assign q = r;
endmodule

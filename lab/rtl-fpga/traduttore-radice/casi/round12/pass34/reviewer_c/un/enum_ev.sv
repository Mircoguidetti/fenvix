module t(input clk, input [3:0] a, output [3:0] q);
enum logic [3:0] {A=1,B=2} n;
reg [3:0] r=0; always @(posedge clk) if ((n) == 0) r <= r + 1; assign q = r;
endmodule

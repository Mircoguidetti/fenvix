module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
reg [7:0] m [0:3]; always @(posedge clk) {m[a[1:0]], m[b[1:0]]} <= {a,b,b,a}; assign w=m[0]; always @* q = m[1];
endmodule

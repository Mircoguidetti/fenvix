module cc(output o); assign o = 1; endmodule
module cz(input [3:0] x, output o); assign o = x[0] & !x[0]; endmodule
module t(input clk, input [3:0] a, d, output reg [3:0] q, output y);
wire z = 0; wire w2 = a[1] & !a[1]; reg [3:0] mm [0:3];
wire w1 [2]; assign w1[0] = 1; assign w1[1] = 0; wire w = w1[0];
assign y = ^w;
always @(posedge clk or posedge w) if (w) q <= q + 5; else q <= d;
endmodule

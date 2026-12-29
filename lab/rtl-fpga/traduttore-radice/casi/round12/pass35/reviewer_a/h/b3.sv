module t(input [3:0] a, b, c, input i, output reg [3:0] y); wire [3:0] m [0:1]; assign m[0]=a; assign m[1]=c; function [3:0] f(input [3:0] x); f = x ^ m[1]; endfunction always @* y=f(m[i]); endmodule

// cf casez in nested call, const arg in a port width
module t(input [7:0] a, output [31:0] g, h); function automatic int f(input [3:0] m); casez (m) 4'b???1: f = 1; 4'b??10: f = 2; 4'b?100: f = 3; 4'b1000: f = 4; default: f = 5; endcase endfunction wire [f(4'b0110)-1:0] w = a; assign g = w; assign h = a[1:0]; endmodule

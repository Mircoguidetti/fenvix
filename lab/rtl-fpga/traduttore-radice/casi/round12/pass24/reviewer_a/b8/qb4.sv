module qb4(input clk, input [7:0] a, b, input signed [3:0] s, input signed [7:0] t, input [3:0] n, output e1, e2, e3, e4, e5, output [7:0] o);
function automatic logic [7:0] fact(input logic [7:0] x); return x <= 1 ? 8'd1 : 8'(x * fact(x - 1)); endfunction localparam logic [7:0] F5 = fact(5); assign e1 = F5 != 120; function automatic int gcd(int x, int y); return y == 0 ? x : gcd(y, x % y); endfunction localparam G = gcd(48, 18); assign e2 = G != 6; assign {e3,e4,e5} = 0; assign o = 0;
endmodule

let f(x) = x + 1;
module oth(input [7:0] a, output [7:0] y); function automatic logic [7:0] f(input logic [7:0] x); for (int i = 0; i < 3; i++) x = x ^ (x << 1); return x; endfunction localparam logic [7:0] T [2] = '{f(3), f(4)}; assign y = f(a) + T[a[0]]; endmodule
module le3(input clk, input [7:0] a, output logic [7:0] q, output [7:0] y); oth o(a, y); always_ff @(posedge clk) q <= f(a); endmodule

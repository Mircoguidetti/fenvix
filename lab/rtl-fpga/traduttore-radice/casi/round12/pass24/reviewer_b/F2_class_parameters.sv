// The parameters of a class given with `c #(value)::f()`, the way of the standard for functions with parameters (IEEE 1800, 13.8). The same four forms on a module have a NOTE, here nothing is said
class mask_c #(parameter logic [3:0] MASK = '1); static function automatic logic [3:0] f(input logic [3:0] x); return x & MASK; endfunction endclass
class any_c #(parameter K = 1); static function automatic logic [15:0] f(input logic [15:0] x); return x ^ {4{~K}}; endfunction endclass
class wide_c #(parameter logic [15:0] P = 0); static function automatic logic [15:0] f(input logic [15:0] x); return x + P; endfunction endclass
class neg_c #(parameter int P = 255); static function automatic logic [31:0] f(input logic [31:0] x); return x + P; endfunction endclass
class wid_c #(parameter K = 1); typedef logic [$bits(K)-1:0] T; endclass
module t1(input [3:0] a, output [3:0] y, output bad); assign y = mask_c#(1)::f(a); assign bad = y != (a & 4'd1); endmodule
module t2(input [15:0] a, output [15:0] y, output bad); assign y = any_c#(1'b1)::f(a); assign bad = y != a; endmodule
module t3(input [15:0] a, output [15:0] y, output bad); assign y = wide_c#(8'd200 + 8'd100)::f(a); assign bad = y != 16'(a + 16'd300); endmodule
module t4(input [31:0] a, output [31:0] y, output bad); assign y = neg_c#(-8'sd1)::f(a); assign bad = y != 32'(a - 32'd1); endmodule
module t5(input [7:0] a, output [31:0] y, output bad); wid_c#(1'b1)::T x; assign x = a; assign y = x; assign bad = y != a[0]; endmodule
module t6(input [3:0] a, output [3:0] y, output bad); typedef mask_c#(1) m; assign y = m::f(a); assign bad = y != (a & 4'd1); endmodule
// the same on modules: here there is the NOTE
module mask_m #(parameter logic [3:0] MASK = '1)(input [3:0] x, output [3:0] y); assign y = x & MASK; endmodule
module t7(input [3:0] a, output [3:0] y, output bad); mask_m #(1) u(a, y); assign bad = y != (a & 4'd1); endmodule

module fb1(input clk, input [7:0] a, b, output [7:0] y, output [8:0] c, output [7:0] z);
 defparam u.K = 5; fb1s u(a, y); logic co; logic [7:0] s; always_comb {co, s} = a + b; assign c = {co, s}; assign {z[3:0], z[7:4]} = s;
endmodule
module fb1s #(parameter K = 1)(input [7:0] a, output [7:0] y); localparam real R = K * 1.5; localparam int N = int'(R); assign y = a * N; endmodule

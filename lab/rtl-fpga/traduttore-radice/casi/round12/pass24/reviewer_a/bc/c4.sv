module c4(input clk, input [15:0] u, input bit [15:0] ub, input signed [7:0] s, input [3:0] n, output e1, e2, e3, e4, e5, output [15:0] o);
logic signed [15:0] t; assign t = s >>> 2; logic [15:0] g; assign g = u + t;
wire [15:0] w [2]; k a (.i(u + 16'(s >>> 2)), .o(w[0])); k b [1:1] (.i(u + 16'(s >>> 2)), .o(w[1])); assign e1 = w[0] != g; assign e2 = w[1] != g; assign e3 = $bits(u + 16'(s >>> 2)) != 16; assign e4 = $countones(u + 16'(s >>> 2)) != $countones(g); assign e5 = (u + 16'(s >>> 2)) !== g; assign o = 0; endmodule module k(input [15:0] i, output [15:0] o); assign o = i;
endmodule

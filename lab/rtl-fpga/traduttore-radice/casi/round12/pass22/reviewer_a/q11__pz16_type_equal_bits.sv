// pz16 type equal bits
module sub #(parameter type T = logic [7:0])(input [7:0] a, output [15:0] o); T x; assign x = a; assign o = x; endmodule
module t(input [7:0] a, output [15:0] g, h); sub #(logic signed [7:0]) u(a, g); assign h = {{8{a[7]}}, a}; endmodule

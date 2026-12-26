//# a5
module c #(parameter type T = logic [7:0], parameter N = $bits(T))(input [15:0] a, output logic [31:0] o); T x; assign x = a; assign o = x >>> 1; endmodule
module t(input clk, input [15:0] a, output [95:0] o); c u(a, o[31:0]); c #(logic signed [7:0]) v(a, o[63:32]); c #(int) w(a, o[95:64]); endmodule

module l_array_dyn(input clk, input we, input [1:0] a, b, input [7:0] d, output [7:0] o); logic [7:0] m [0:3]; always @* if (we) m[a] = d; assign o = m[b]; endmodule

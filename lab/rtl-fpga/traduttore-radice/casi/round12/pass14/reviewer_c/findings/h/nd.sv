module nd(input clk, c, input [7:0] a, b, output [7:0] o); wire [7:0] w [2]; assign w[0] = a; assign o = w[c]; endmodule

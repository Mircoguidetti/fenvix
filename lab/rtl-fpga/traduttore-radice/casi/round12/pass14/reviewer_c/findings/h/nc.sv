module nc(input clk, c, input [7:0] a, b, output [7:0] o); logic [7:0] m [4]; wire [7:0] w; assign w[3:0] = a[3:0]; assign o = w;  endmodule

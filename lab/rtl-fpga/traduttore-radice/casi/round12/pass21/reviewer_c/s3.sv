module sf0(input clk, input [3:0] x, output logic [3:0] o);
 wire [1:0] w; assign w = x[1:0]; assign w = x[3:2]; assign o = w;
endmodule

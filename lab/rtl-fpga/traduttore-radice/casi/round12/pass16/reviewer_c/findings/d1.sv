module d1(input clk, input en, input [31:0] a, input [7:0] d, output logic [7:0] o);
 wire [7:0] w; assign w[3:0] = a[3:0]; assign w[3:0] = d[3:0]; assign w[7:4] = 0;
 assign o = w;
endmodule

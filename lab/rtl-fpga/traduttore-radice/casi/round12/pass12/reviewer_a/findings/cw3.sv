module cw3(input clk, input [3:0] a, output logic [3:0] y, output [3:0] w);
 logic [3:0] r = 2; always @(posedge clk) r <= r ^ a; assign w = r ^ 4'd3; wire c0 = w == 0; always @(c0) y = r; 
endmodule

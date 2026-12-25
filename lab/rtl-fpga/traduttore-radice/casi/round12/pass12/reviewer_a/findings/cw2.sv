module cw2(input clk, input [3:0] a, output logic [3:0] y, output [3:0] w);
 logic [3:0] r = 2; assign w = r + 4'd3; wire empty = w == 0; always @(posedge clk or negedge empty) if (!empty) y <= 4'd9; else y <= a;
endmodule

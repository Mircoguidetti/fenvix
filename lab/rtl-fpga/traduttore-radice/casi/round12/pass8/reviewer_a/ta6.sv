module ta6(input clk, input [1:0] i, input [7:0] a, b, input [31:0] e, output logic [39:0] y, output logic q);
 logic [15:0] m[4]; always_ff @(posedge clk) m[i] <= {a, b}; assign y = {32'(m[i]-m[0]), b} >> 9; assign q = {32'(m[i]-m[0]), b} >> 9 == 40'(e);
endmodule

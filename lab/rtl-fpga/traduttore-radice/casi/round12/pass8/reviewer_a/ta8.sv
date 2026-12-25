module ta8(input clk, input [1:0] i, input [7:0] a, b, input [31:0] e, output logic [47:0] y);
 logic [15:0] m[4]; always_ff @(posedge clk) m[i] <= {a, b}; assign y = {8'(e), b, 32'(m[i]-m[0])} >> 6;
endmodule

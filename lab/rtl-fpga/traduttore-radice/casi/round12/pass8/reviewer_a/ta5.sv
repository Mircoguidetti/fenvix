module ta5(input clk, input [1:0] i, input [7:0] a, b, input [31:0] e, output logic [95:0] y);
 logic [15:0] m[4]; always_ff @(posedge clk) m[i] <= {a, b}; assign y = {24'(e), 32'(m[i]-m[0]), a, b, 24'(e)} >> 43;
endmodule

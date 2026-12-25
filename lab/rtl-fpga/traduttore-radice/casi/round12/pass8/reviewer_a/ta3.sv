module ta3(input clk, input [1:0] i, input [7:0] a, b, input [31:0] e, output logic [51:0] y);
 logic [15:0] m[4]; always_ff @(posedge clk) m[i] <= {a, b}; wire [51:0] t = {12'(e), 32'(m[i]-m[0]), b}; assign y = {8'd0, t[51:8]};
endmodule

module ma2(input clk, input [2:0] i, input [15:0] p, q, input [7:0] d, input we, output logic [63:0] y);
 logic [7:0] m[8]; always_ff @(posedge clk) if (we) m[i] <= d; assign y = {32'(p) * 32'(q), 24'd0, m[i]};
endmodule

module y9(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic g; always_comb g <= clk & en; wire g2 = g; logic [7:0] z; always_ff @(posedge g2) z <= d; assign o = z;
endmodule

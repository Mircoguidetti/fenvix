module p4(input clk [2], input sel, input [7:0] d, output logic [7:0] q);
 wire c = sel ? clk[1] : clk[0];
 always_ff @(posedge c) q <= d;
endmodule

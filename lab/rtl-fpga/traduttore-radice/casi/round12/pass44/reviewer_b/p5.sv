module p5(input clk [1:0][1:0], input [7:0] d, output logic [7:0] q);
 always_ff @(posedge clk[1][0]) q <= d;
endmodule

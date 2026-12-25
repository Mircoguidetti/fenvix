module cc14(input clk, input [7:0] a, output logic [7:0] q);
 logic [7:0] w; always_comb w = 0; always_comb w = a; always_ff @(posedge clk) q <= w;
endmodule

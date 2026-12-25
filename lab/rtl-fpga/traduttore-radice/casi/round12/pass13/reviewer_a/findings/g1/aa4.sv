module aa4(input clk, input [7:0] d, output logic [7:0] q);
 logic [1:0] s; initial begin s = 2; s <= 0; end
 wire g = s[1]; wire k = clk & g;
 always_ff @(posedge k) q <= d;
endmodule

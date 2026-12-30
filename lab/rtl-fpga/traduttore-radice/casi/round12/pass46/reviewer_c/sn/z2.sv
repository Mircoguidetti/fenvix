module z2 #(parameter int W = 8, parameter int EXT = 0) (input clk, input [W-1:0] a, output logic [W+EXT-1:0] y, output logic [W-1:0] z); // replicate of zero times, part select of all the bits
always_ff @(posedge clk) begin y <= {{EXT{a[W-1]}}, a}; z <= {a[0 +: W/2], a[W-1 -: W/2]}; end endmodule

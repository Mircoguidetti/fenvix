module m05 #(parameter W = 33) (input clk, input [W-1:0] a, b, output logic [2*W-1:0] p, output logic [W-1:0] h); // odd widths over 32 and 64
always_ff @(posedge clk) begin p <= a * b; h <= (2*W)'(a) * b >> W; end endmodule

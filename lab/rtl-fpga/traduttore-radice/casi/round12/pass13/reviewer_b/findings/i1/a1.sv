module a1(input clk, input [3:0] a, output logic [3:0] e, f, g, h, output logic [7:0] v); initial e <= 1; initial e = 7; initial begin f <= 2; f = 3; end initial begin g = 1; g <= 5; g <= 6; end initial h <= 4; initial h <= 9; initial begin v = 8'hff; v[3:0] <= 2; v[7] = 0; end
 always_ff @(posedge clk) begin e <= e + a; f <= f ^ a; g <= g + a; h <= h - a; v <= v + a; end endmodule

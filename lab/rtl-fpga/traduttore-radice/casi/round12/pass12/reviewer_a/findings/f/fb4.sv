module fb4(input clk, input [7:0] a, input v, output logic [7:0] y, output logic o);
 bb4 b[1:0](.clk, .d({a, y}), .v({v, ~v}), .q({y2, y1}), .o(oo)); wire [7:0] y1, y2; wire [1:0] oo; always_comb begin y = y1 ^ {y1[0], 7'd3}; o = ^oo ^ y2[0]; end
endmodule
module bb4(input clk, input [7:0] d, input v, output logic [7:0] q, output o); always_ff @(posedge clk) if (v) q <= d; assign o = q > 9; endmodule

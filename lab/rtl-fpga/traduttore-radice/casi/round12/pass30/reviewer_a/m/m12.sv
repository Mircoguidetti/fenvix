module m12(input clk, input we, input sw, input [9:0] a, input [9:0] b, input [7:0] d, output reg [7:0] y, output reg [7:0] z);
logic [7:0] m [2][300]; function automatic logic [7:0] f(input logic [7:0] x [300], input [8:0] i); return x[i]; endfunction always_ff @(posedge clk) begin if (we) m[a[9]][a[8:0]] <= d; y <= f(m[1], b[8:0]); z <= f(m[0], 9'd3); end
endmodule

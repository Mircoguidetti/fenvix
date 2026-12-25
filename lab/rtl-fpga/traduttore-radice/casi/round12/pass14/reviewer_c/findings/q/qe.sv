module qe(input clk, c, input [7:0] a, b, output [7:0] o); logic [7:0] x = 0, q; wire [7:0] w = x + 1; wire [7:0] v = w ^ a; always @(posedge clk) begin q = v; x = x + b; end assign o = q; endmodule

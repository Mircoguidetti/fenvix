module qf(input clk, c, input [7:0] a, b, output [7:0] o); logic [7:0] x = 0, q, l; always_latch if (!c) l = x + 1; always @(posedge clk) begin q = l; x = x + b; end assign o = q; endmodule

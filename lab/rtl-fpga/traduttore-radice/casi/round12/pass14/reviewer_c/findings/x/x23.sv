module x23(input clk, c, input [7:0] a, b, output [7:0] o); logic [7:0] m [16]; assign o = m[b[3:0]]; logic [4:0] p = 0; always_ff @(posedge clk) begin p <= p + 1; m[p] <= b; end endmodule

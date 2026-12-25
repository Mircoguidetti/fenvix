module x24(input clk, c, input [7:0] a, b, output [7:0] o); logic [7:0] m [16]; assign o = m[b[3:0]]; integer p; always_ff @(posedge clk) begin p <= p + 1; m[p] <= b; end endmodule

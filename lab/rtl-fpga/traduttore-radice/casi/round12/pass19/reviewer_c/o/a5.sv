interface bus(input clk); logic v; logic [7:0] d; modport m(output v, d); modport s(input v, d); endinterface
module p(input clk, input [7:0] a, bus.m b); always_ff @(posedge clk) begin b.v <= ^a; b.d <= a + 1; end endmodule
module c(input clk, bus.s b, output reg [7:0] q); always_ff @(posedge clk) if (b.v) q <= b.d; endmodule
module t(input clk, input [7:0] a, output [7:0] q); bus b(clk); p x(clk, a, b); c y(clk, b, q); endmodule

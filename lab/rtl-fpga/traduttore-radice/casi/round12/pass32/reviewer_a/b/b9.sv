// b9 default port read in declaration
module s(input clk, input e = 1'b1, input [3:0] a, output logic [3:0] q); logic r = e; always_ff @(posedge clk) begin r <= ~r; if (r) q <= a; end endmodule
module t(input clk, input e, input [3:0] a, output [3:0] q); s u(.clk, .e, .a, .q); endmodule

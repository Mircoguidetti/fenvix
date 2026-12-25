module t(input clk, input [3:0] a, output logic [3:0] o, p); always_ff @(posedge clk) begin o <= (a === 4'bx) ? 1 : a; p <= a[0] ? 4'bx01x : a; end endmodule

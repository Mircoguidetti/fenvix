module t_autov(input clk, input [7:0] a, output logic [7:0] o); always_ff @(posedge clk) begin automatic logic [7:0] x; x = a + 1; if (x[0]) x = x << 1; o <= x ^ o; end endmodule

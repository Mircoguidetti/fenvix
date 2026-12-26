// d5 assert pass action
module t(input clk, input [7:0] a, output logic [7:0] g, h); always_ff @(posedge clk) begin assert (a[0]) g <= 1; else g <= a; h <= a[0] ? 1 : a; end endmodule

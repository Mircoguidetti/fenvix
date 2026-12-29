module t(input clk, input [7:0] a, output logic [7:0] y); always_ff @(posedge clk) begin automatic logic [7:0] x = a; while (x[0]) x = x >> 1; y <= x; end endmodule

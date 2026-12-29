module t(input clk, input [2047:0] a, input [10:0] i, j, output logic [2047:0] q, output logic e, g); always_ff @(posedge clk) begin q <= (q << i) ^ (a >> j); e <= q == a; g <= q > a; end endmodule

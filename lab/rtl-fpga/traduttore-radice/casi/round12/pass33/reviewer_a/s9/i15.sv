module t(input clk, input [3:0] a, output logic [3:0] y, z); always_ff @(posedge clk) begin int k; k = a; y <= k++ + 1; z <= ++k; k += 2; if (k-- > 5) y <= k; end endmodule

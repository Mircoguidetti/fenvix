module t(input clk, input [7:0] s, k, input [4:0] a, b, input d, e, output logic [31:0] q); always_ff @(posedge clk) begin if (s==200) q[a] <= d; if (k==77) q[b] <= e; end endmodule

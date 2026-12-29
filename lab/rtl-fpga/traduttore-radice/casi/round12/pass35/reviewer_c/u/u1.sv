module t(input clk, input [7:0] s, k, input [7:0] d, e, output logic [7:0] q); always_ff @(posedge clk) begin if (s==200) q <= d; if (k==77) q[3:0] <= e[3:0]; end endmodule

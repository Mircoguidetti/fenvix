module t(input clk, input [7:0] s, k, input [5:0] a, b, input [3:0] d, e, output logic [255:0] q); always_ff @(posedge clk) begin if (s==200) q[a*4+:4] <= d; if (k==77) q[b*4+:4] <= e; end endmodule

module f1(input clk, input [23:0] d, input v, output logic [7:0] q, output logic [7:0] n); always_ff @(posedge clk) begin if (v) q<=d[15:8]; n<=n+d[7:0]; end endmodule

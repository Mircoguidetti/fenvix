module t(input clk, input [31:0] a, input [4:0] n, output logic [7:0] o, p); always_ff @(posedge clk) begin o <= a[n -: 8]; p <= a[n +: 8]; end endmodule

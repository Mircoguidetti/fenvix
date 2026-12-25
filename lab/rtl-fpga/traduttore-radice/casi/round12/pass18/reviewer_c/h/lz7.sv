module t(input clk, input [7:0] a, output logic [7:0] o, p); logic [95:0] m; logic [6:0] n; always_ff @(posedge clk) begin m = '1; n = 90; o <= m[n +: 8] + 1; p <= m[n +: 8]; end endmodule

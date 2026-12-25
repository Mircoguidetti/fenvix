module t(input clk, input [95:0] a, output logic [7:0] o [800]); wire [6:0] n = 40; for (genvar i = 0; i < 800; i++) begin : g always_ff @(posedge clk) o[i] <= a[n +: 8] + i; end endmodule

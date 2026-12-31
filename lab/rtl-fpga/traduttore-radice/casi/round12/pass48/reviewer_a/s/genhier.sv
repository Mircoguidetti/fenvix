
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
for (genvar k = 0; k < 4; k++) begin : g logic [7:0] r; always_ff @(posedge clk) r <= a[8*k +: 8]; end assign y = {g[3].r, g[2].r, g[1].r, g[0].r};
endmodule

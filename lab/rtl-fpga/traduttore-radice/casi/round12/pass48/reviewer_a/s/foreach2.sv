
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [3:0] m [4][2]; always_ff @(posedge clk) foreach (m[p, q]) if (en) m[p][q] <= a[4*(p*2+q) +: 4]; always_comb foreach (m[p, q]) y[4*(p*2+q) +: 4] = m[p][q];
endmodule

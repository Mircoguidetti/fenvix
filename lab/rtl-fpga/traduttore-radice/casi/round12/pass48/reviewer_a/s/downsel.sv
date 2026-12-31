
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
logic [127:0] r; always_ff @(posedge clk) if (en) r[i*8 + 7 -: 8] <= a[7:0]; assign y = r[127 - 8*i -: 8];
endmodule

module lzs(input logic clk, input logic [31:0] a, b, output logic [5:0] lz, output logic [31:0] n); logic [31:0] d;
always_comb begin d = a > b ? a - b : b - a; lz = 0; for (int i = 0; i < 32; i++) if (d[i]) lz = 6'(31 - i); end always_ff @(posedge clk) n <= d << lz; endmodule

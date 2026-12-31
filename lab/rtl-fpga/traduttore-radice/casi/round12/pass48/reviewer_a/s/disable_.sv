
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
always_comb begin : o y = 0; for (int k = 0; k < 32; k++) begin : i_ if (a[k]) begin y = k; disable o; end end end
endmodule

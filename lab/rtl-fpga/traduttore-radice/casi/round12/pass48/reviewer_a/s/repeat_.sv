
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
always_comb begin y = a; repeat (4) y = {y[30:0], y[31] ^ y[21]}; end
endmodule

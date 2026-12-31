
module disable_blk (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
always_comb begin y = 0; begin : f for (int i = 0; i < 16; i++) if (d[i]) begin y = i; disable f; end end end
endmodule

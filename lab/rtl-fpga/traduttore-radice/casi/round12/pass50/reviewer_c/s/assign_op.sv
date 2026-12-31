
module assign_op (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
always_ff @(posedge clk or negedge rst_n) if (!rst_n) y <= 0; else begin automatic logic [15:0] k = d; k *= e; k %= 251; k <<= 1; k |= 1; y <= k; end
endmodule

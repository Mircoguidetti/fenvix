module sub(input logic clk, input logic rn = 1'b1, input logic [3:0] d, output logic [3:0] q); always_ff @(posedge clk or negedge rn) if (!rn) q <= 0; else q <= d; endmodule
module t(input logic clk, rst_n, sft, input logic [3:0] d, output logic [3:0] q); wire rn = rst_n & ~sft; sub u(clk, rn, d, q); endmodule

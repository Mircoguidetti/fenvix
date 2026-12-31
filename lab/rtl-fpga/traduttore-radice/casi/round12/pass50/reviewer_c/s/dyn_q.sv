
module dyn_q (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
int q [$]; always_ff @(posedge clk) y <= d;
endmodule

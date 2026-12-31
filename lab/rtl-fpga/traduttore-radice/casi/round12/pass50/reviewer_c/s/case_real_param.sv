
module case_real_param (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
parameter real F = 1.5; localparam int K = int'(F * 4.0); assign y = d * K;
endmodule

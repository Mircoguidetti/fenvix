module dp #(parameter K = 1) (input [15:0] x, output [15:0] z); assign z = x + K; endmodule
module def_param (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
dp u (d, y); defparam u.K = 7;
endmodule

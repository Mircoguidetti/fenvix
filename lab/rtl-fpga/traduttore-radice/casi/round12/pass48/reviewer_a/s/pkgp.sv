package k; localparam logic [31:0] P [4] = '{1, 2, 3, 4}; function automatic logic [31:0] f(logic [31:0] x); return x ^ P[x[1:0]]; endfunction endpackage
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
import k::*; assign y = P[i[1:0]] ^ f(a);
endmodule

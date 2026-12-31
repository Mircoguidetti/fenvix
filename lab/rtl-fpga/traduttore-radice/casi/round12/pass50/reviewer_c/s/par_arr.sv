module pa #(parameter int K [4] = '{1, 2, 3, 4}, parameter logic [7:0] W [2][2] = '{default: 0}) (input logic [1:0] i, output logic [15:0] z); assign z = K[i] + W[i[1]][i[0]]; endmodule
module par_arr (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
pa #(.K('{5, 6, 7, 8}), .W('{'{1, 2}, '{3, 4}})) u (a[1:0], y);
endmodule

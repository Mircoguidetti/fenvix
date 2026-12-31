
module packed_arr_func (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
typedef logic [3:0][3:0] n_t; function automatic n_t rot(input n_t x, input logic [1:0] k); for (int i = 0; i < 4; i++) rot[i] = x[2'(i + k)]; endfunction assign y = rot(d, a[1:0]);
endmodule

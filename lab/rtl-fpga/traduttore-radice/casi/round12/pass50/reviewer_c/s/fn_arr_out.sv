typedef logic [15:0] a_t [4];
module fn_arr_out (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
a_t m, n; function automatic a_t f(input a_t k); foreach (k[i]) f[i] = k[3 - i]; endfunction always_ff @(posedge clk) if (v) m <= f(n); always_comb begin foreach (n[i]) n[i] = d + 16'(i); end assign y = m[a[1:0]];
endmodule


module min_arr (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] m [4]; always_comb foreach (m[i]) m[i] = d >> i; always_comb begin y = '1; foreach (m[i]) if (m[i] < y) y = m[i]; end
endmodule

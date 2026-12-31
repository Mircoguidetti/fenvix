
module arr_reduce (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] m [4]; always_comb foreach (m[i]) m[i] = d >> i; assign y = m.sum() + m.xor();
endmodule

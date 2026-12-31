
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
typedef logic [7:0] v_t [4]; function automatic v_t f(input logic [31:0] x); for (int k = 0; k < 4; k++) f[k] = x[8*k +: 8] + 8'(k); endfunction v_t v; assign v = f(a); always_ff @(posedge clk) y <= {v[3], v[2], v[1], v[0]};
endmodule

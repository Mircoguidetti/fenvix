
module ro_comb_loop (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] c; assign c[0] = v; for (genvar i = 1; i < 16; i++) assign c[i] = c[i-1] & d[i]; assign y = c;
endmodule

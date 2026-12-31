
module latch_en_arr (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] m [4]; for (genvar i = 0; i < 4; i++) always_latch if (!clk && v && a[1:0] == i) m[i] = d; assign y = m[b[1:0]];
endmodule

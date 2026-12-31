
module arr_reduce_with (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [3:0][3:0] m; assign m = d; logic [3:0] k [4]; always_comb foreach (k[i]) k[i] = m[i]; assign y = k.sum() with (16'(item));
endmodule

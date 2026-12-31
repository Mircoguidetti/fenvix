
module vec_ptr_mem (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [255:0] m; always_ff @(posedge clk) if (v) m[{a, b[0]} * 16 +: 16] <= d; assign y = m[{b, a[0]} * 16 +: 16];
endmodule

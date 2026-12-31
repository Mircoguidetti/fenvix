
module mem_rst_loop (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] m [32]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < 32; i++) m[i] <= 0; else if (v) m[{a, b[1:0]}] <= m[{a, b[1:0]}] + d; assign y = m[{b, a[1:0]}];
endmodule

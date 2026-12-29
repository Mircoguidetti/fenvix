module t(input logic clk, input logic [2:0] u, input logic [15:0] d, output logic [63:0] q); logic [64:1] w = 0; always_ff @(posedge clk) w[u*8 +: 16] <= d; assign q = w; endmodule

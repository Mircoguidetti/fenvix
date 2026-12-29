module t(input logic clk, input logic x, input logic [127:0] d, output logic [128:0] q);
 logic [128:0] r; assign r[128] = x;
 always_ff @(posedge clk) for (int i=0;i<128;i++) r[i] <= r[128-i] ^ d[i];
 assign q = r; endmodule

module t(input logic clk, input logic x, input logic [127:0] d, output logic [128:0] q);
 logic [127:0] r; logic [128:0] f; assign f = {x, r};
 always_ff @(posedge clk) for (int i=0;i<128;i++) r[i] <= f[128-i] ^ d[i];
 assign q = f; endmodule

module p2(input clk, input rst, input [31:0] idx, input [511:0] d, output logic [511:0] q);
 always_ff @(posedge clk) if (rst) q<=0; else for (int i=0;i<512;i++) if (d[i]) q[idx ^ i] <= d[(i*7)%512]; endmodule

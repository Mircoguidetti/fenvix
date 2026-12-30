module k27(input ck_i, rst_ni, input [3:0] cg, input [3:0][7:0] d, output logic [3:0][7:0] q); // gated clocks in a vector with an always_latch for all
logic [3:0] l, g; always_latch if (!ck_i) l = cg; assign g = l & {4{ck_i}}; for (genvar i = 0; i < 4; i++) always_ff @(posedge g[i] or negedge rst_ni) if (!rst_ni) q[i] <= 0; else q[i] <= d[i]; endmodule

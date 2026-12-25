module r_gated(input clk, rst_n, input quiet, input [3:0] d, output logic [3:0] q); wire r = rst_n & ~quiet; always_ff @(posedge clk or negedge r) if (!r) q <= 4'h3; else q <= q + d; endmodule

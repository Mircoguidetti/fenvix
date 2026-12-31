module k1(input tck, sysclk, scan_en, scan_clk, por_n, ce, input [3:0] d, output logic [3:0] q, output logic r);
 wire ck = scan_en ? scan_clk : sysclk; wire g; logic l; always_latch if (!sysclk) l = ce; assign g = sysclk & l;
 always_ff @(posedge ck or negedge por_n) if (!por_n) q <= 0; else q <= scan_en ? {q[2:0], d[0]} : d; always_ff @(posedge g) r <= ^q; endmodule

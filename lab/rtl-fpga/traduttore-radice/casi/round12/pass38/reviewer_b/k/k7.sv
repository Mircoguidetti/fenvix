module k7(input clk, input ck2, rst_n, input [7:0] d, input s, output logic [7:0] q, r, output o);
logic s0, s1; always_ff @(negedge clk or negedge rst_n) if (!rst_n) s0 <= 0; else s0 <= s & ~s1; always_ff @(negedge ck2 or negedge rst_n) if (!rst_n) s1 <= 0; else s1 <= ~s & ~s0; assign o = clk & s0 | ck2 & s1; always_ff @(posedge o or negedge rst_n) if (!rst_n) q <= 0; else q <= d ^ q; always_ff @(posedge clk) r <= q;
endmodule

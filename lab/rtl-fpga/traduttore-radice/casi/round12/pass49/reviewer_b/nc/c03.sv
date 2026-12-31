module c03(input clk, rst_n, input sel, input [7:0] d, output logic [7:0] q, r, output co);
 // divider and glitch-free clock mux
 logic [1:0] dv; always_ff @(posedge clk or negedge rst_n) if (!rst_n) dv <= 0; else dv <= dv + 1;
 logic s0, s1; wire c0 = dv[0], c1 = dv[1];
 always_ff @(negedge c0 or negedge rst_n) if (!rst_n) s0 <= 1; else s0 <= ~sel & ~s1;
 always_ff @(negedge c1 or negedge rst_n) if (!rst_n) s1 <= 0; else s1 <= sel & ~s0;
 assign co = c0 & s0 | c1 & s1;
 always_ff @(posedge co or negedge rst_n) if (!rst_n) q <= 0; else q <= q + d;
 always_ff @(posedge clk) r <= q;
endmodule

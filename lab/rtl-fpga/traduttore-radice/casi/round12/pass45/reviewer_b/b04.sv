module b04(input clk, input rst_n, input test, input [1:0] div, input [7:0] d, output logic [7:0] q0, q1, q2, output logic ck);
 // clock divider, mux glitch free, neg-edge
 logic [2:0] c; logic s0, s1, e0, e1; wire dc = c[div]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) c <= 0; else c <= c + 1;
 always_ff @(negedge clk or negedge rst_n) if (!rst_n) e0 <= 0; else e0 <= test & ~e1; always_ff @(negedge dc or negedge rst_n) if (!rst_n) e1 <= 0; else e1 <= ~test & ~e0;
 assign ck = (clk & e0) | (dc & e1); always_ff @(posedge ck or negedge rst_n) if (!rst_n) q0 <= 0; else q0 <= d;
 always_ff @(negedge ck) q1 <= q0 + d; always_ff @(posedge clk) q2 <= q1 ^ q0;
endmodule

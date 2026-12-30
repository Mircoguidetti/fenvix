// decoders and orders: a decoder on an address made by a latch, in a gated domain, read by a clocked process at the same edge, with 80 places, and by an asynchronous reset
module w02 #(parameter N = 71) (input logic clk, en, input logic [6:0] a, b, input logic [N-1:0] m, output logic [N-1:0] y, z, output logic o, output logic [3:0] q);
  logic [6:0] l; always_latch if (!clk) l = a; logic [6:0] r; always_ff @(posedge clk) r <= b; wire [N-1:0] h, g; for (genvar i = 0; i < N; i++) begin assign h[i] = l == 7'(i), g[i] = r == 7'(i); end
  always_ff @(posedge clk) begin y <= h & m; if (|(g & m)) z <= g ^ h; end wire rs = g[3] | g[70]; always_ff @(posedge clk or posedge rs) if (rs) q <= 0; else q <= q + 1; wire ck2 = clk & h[5]; always_ff @(posedge ck2) o <= ~o;
endmodule

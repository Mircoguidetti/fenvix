// decoders with more than 64 places used in every way: the address is a register, an input, a sum, 7 to 12 bits; one hot select, masks, two decoders on the same address, != as well
module k01 #(parameter N = 130) (input logic clk, rst, input logic [8:0] a, input logic [7:0] b, input logic [11:0] c, input logic [N-1:0] m, input logic [N-1:0][3:0] d, output logic [N-1:0] h, g, k, output logic [3:0] q, output logic o, output logic [9:0] n);
  logic [8:0] r; always_ff @(posedge clk) if (rst) r <= '0; else r <= r + a; wire [7:0] s = b + r[7:0];
  for (genvar i = 0; i < N; i++) begin assign h[i] = r == 9'(i) || a == 9'(i + 100), g[i] = s != 8'(i) & m[i], k[i] = c[11:3] == 9'(3 * i) ? m[i] : m[N-1-i]; end
  always_comb begin q = '0; for (int i = 0; i < N; i++) if (r == i) q |= d[i]; o = 0; for (int i = 0; i < N; i++) o |= m[i] & (s == i); end
  always_ff @(posedge clk) begin n <= '0; for (int i = 0; i < N; i++) if (h[i]) n <= 10'(i) + 10'(g[i]); end
endmodule

//TOP top
// g: as the source writes it. h: the value of the standard, one place at a time (f and q have a sign, so f - q and 2'(f - q) have it too: 1 - (-1) = 2 -> -2, that is outside of [8:1])
typedef struct packed {logic [2:0] x; struct packed {logic [1:0] hi; logic signed [1:0] f;} g;} s_t;
module top(input s_t s, input signed [1:0] q, input a, output logic [8:1] g, h);
  logic signed [1:0] k; assign k = s.g.f - q;
  always_comb begin g = '0; g[2'(s.g.f - q)] = a; end
  always_comb begin h = '0; for (int j = 1; j <= 8; j++) if (j == 32'(signed'(k))) h[j] = a; end
endmodule

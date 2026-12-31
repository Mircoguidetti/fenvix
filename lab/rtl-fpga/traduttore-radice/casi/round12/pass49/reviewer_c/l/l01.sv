//C l01 clk=2
// latch array weights with write pulses, shadow registers, time borrowing, two phase
module l01 #(parameter N = 4, W = 8)(input clk, rst_n, input we, input [1:0] a, input [N-1:0] be, input [N-1:0][W-1:0] d, input [1:0] ra, output logic [N-1:0][W-1:0] q, output logic signed [19:0] s, input signed [7:0] x);
  logic [N-1:0][W-1:0] dq; logic [3:0][N-1:0] wl, wlq; logic [3:0][N-1:0][W-1:0] m;
  always_ff @(posedge clk) if (we) dq <= d; always_comb begin wl = '0; if (we) wl[a] = be; end
  always_latch if (!clk) wlq = wl;
  for (genvar i = 0; i < 4; i++) for (genvar j = 0; j < N; j++) begin : g wire e = clk & wlq[i][j]; always_latch if (e) m[i][j] = dq[j]; end
  assign q = m[ra]; logic signed [19:0] t; always_comb begin t = '0; for (int j = 0; j < N; j++) t += 20'($signed(q[j]) * x); end always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= '0; else s <= t;
endmodule

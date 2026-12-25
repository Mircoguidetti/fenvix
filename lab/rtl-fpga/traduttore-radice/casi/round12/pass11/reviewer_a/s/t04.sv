module t04(input wclk, input rclk, input we, re, input [7:0] d, output logic [7:0] q, output logic full, empty);
 logic [7:0] m [8]; logic [3:0] wp = 0, rp = 0, wg = 0, rg = 0, w1 = 0, w2 = 0, r1 = 0, r2 = 0; wire [3:0] wn = wp + (we & ~full), rn = rp + (re & ~empty);
 always_ff @(posedge wclk) begin if (we && !full) m[wp[2:0]] <= d; wp <= wn; wg <= wn ^ (wn >> 1); {r2, r1} <= {r1, rg}; full <= (wn ^ (wn >> 1)) == {~r2[3:2], r2[1:0]}; end
 always_ff @(posedge rclk) begin rp <= rn; rg <= rn ^ (rn >> 1); {w2, w1} <= {w1, wg}; empty <= (rn ^ (rn >> 1)) == w2; if (re) q <= m[rp[2:0]]; end
endmodule

module ga2(input clk, clk2, input rst_n, input [7:0] d, input wr, rd, output logic [7:0] q, output full, empty);
 logic [7:0] m [8]; logic [3:0] wp, rp, wg, rg, wg1, wg2, rg1, rg2; wire [3:0] wn = wp + (wr & ~full), rn = rp + (rd & ~empty);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) {wp, wg, rg1, rg2} <= '0; else begin wp <= wn; wg <= wn ^ (wn >> 1); {rg2, rg1} <= {rg1, rg}; if (wr & ~full) m[wp[2:0]] <= d; end
 always_ff @(posedge clk2 or negedge rst_n) if (!rst_n) begin {rp, rg, wg1, wg2} <= '0; q <= 0; end else begin rp <= rn; rg <= rn ^ (rn >> 1); {wg2, wg1} <= {wg1, wg}; if (rd & ~empty) q <= m[rp[2:0]]; end
 assign full = wg == {~rg2[3:2], rg2[1:0]}; assign empty = rg == wg2;
endmodule

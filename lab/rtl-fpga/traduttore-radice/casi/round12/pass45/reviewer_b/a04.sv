// clock gate + async fifo gray
module cg(input clk, en, te, output g); logic l; always_latch if (!clk) l = en | te; assign g = clk & l; endmodule
module a04(input wclk, rclk, rst_n, te, input w, r, input [7:0] d, output logic [7:0] q, output full, empty);
 logic [3:0] wp, rp, wg, rg, wg1, wg2, rg1, rg2; logic [7:0] m[8]; wire gw, gr; wire we = w & ~full, re = r & ~empty;
 cg cw(wclk, we, te, gw); cg cr(rclk, re, te, gr);
 function automatic [3:0] gray(input [3:0] x); return x ^ (x >> 1); endfunction
 always_ff @(posedge gw or negedge rst_n) if (!rst_n) begin wp <= 0; wg <= 0; end else if (we) begin wp <= wp + 1; wg <= gray(wp + 4'd1); end
 always_ff @(posedge gw) if (we) m[wp[2:0]] <= d;
 always_ff @(posedge gr or negedge rst_n) if (!rst_n) begin rp <= 0; rg <= 0; q <= 0; end else if (re) begin rp <= rp + 1; rg <= gray(rp + 4'd1); q <= m[rp[2:0]]; end
 always_ff @(posedge rclk or negedge rst_n) if (!rst_n) {wg2, wg1} <= 0; else {wg2, wg1} <= {wg1, wg};
 always_ff @(posedge wclk or negedge rst_n) if (!rst_n) {rg2, rg1} <= 0; else {rg2, rg1} <= {rg1, rg};
 assign empty = rg == wg2, full = wg == {~rg2[3:2], rg2[1:0]};
endmodule

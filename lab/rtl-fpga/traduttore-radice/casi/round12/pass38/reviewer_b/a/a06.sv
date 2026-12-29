module a06(input ck1, input ck2, input rst_n, input we, input [9:0] d, input re, output full, output empty, output logic [9:0] q);
 logic [9:0] m [8]; logic [3:0] wb, wg, rb, rg, w1, w2, r1, r2; wire [3:0] wn = wb + (we & ~full), rn = rb + (re & ~empty);
 assign full = wg == {~r2[3:2], r2[1:0]}; assign empty = rg == w2; assign q = m[rb[2:0]];
 always_ff @(posedge ck1 or negedge rst_n) if (!rst_n) {wb, wg, r1, r2} <= '0; else begin wb <= wn; wg <= wn ^ (wn >> 1); {r2, r1} <= {r1, rg}; end
 always_ff @(posedge ck1) if (we & ~full) m[wb[2:0]] <= d;
 always_ff @(posedge ck2 or negedge rst_n) if (!rst_n) {rb, rg, w1, w2} <= '0; else begin rb <= rn; rg <= rn ^ (rn >> 1); {w2, w1} <= {w1, wg}; end
endmodule

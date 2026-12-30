module gray #(parameter W = 4)(input clk, rst_n, inc, output logic [W-1:0] b, g); wire [W-1:0] n = b + W'(inc); always_ff @(posedge clk, negedge rst_n) if (!rst_n) {b, g} <= '0; else begin b <= n; g <= n ^ (n >> 1); end endmodule
module x4 #(parameter A = 3, W = 40)(input wc, rc, rst_n, we, re, input [W-1:0] d, output logic full, empty, output logic [W-1:0] q, output logic [A:0] lvl);
 logic [A:0] wb, wg, rb, rg, wg1, wg2, rg1, rg2, bb; logic [W-1:0] m [2**A]; wire push = we & ~full, pop = re & ~empty;
 gray #(A+1) w(wc, rst_n, push, wb, wg); gray #(A+1) r(rc, rst_n, pop, rb, rg);
 always_ff @(posedge rc or negedge rst_n) if (!rst_n) {wg2, wg1} <= '0; else {wg2, wg1} <= {wg1, wg}; always_ff @(posedge wc or negedge rst_n) if (!rst_n) {rg2, rg1} <= '0; else {rg2, rg1} <= {rg1, rg};
 always_ff @(posedge wc) if (push) m[wb[A-1:0]] <= d; always_ff @(posedge rc) if (pop) q <= m[rb[A-1:0]];
 assign empty = rg == wg2, full = wg == {~rg2[A:A-1], rg2[A-2:0]};
 always_comb begin bb[A] = rg2[A]; for (int i = A - 1; i >= 0; i--) bb[i] = bb[i+1] ^ rg2[i]; end assign lvl = wb - bb;
endmodule

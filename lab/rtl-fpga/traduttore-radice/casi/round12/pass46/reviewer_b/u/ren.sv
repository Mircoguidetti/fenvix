module ren #(A=32, P=6, W=8) (input clk, rst, input [W-1:0] v, input [W-1:0][4:0] s1, s2, rd, input [W-1:0][P-1:0] fr, output logic [W-1:0][P-1:0] p1, p2, old, input restore, input [A-1:0][P-1:0] ck);
 logic [P-1:0] map [A], m [A]; always_comb begin m = map; for (int i=0;i<W;i++) begin p1[i] = m[s1[i]]; p2[i] = m[s2[i]]; old[i] = m[rd[i]]; if (v[i] && rd[i] != 0) m[rd[i]] = fr[i]; end if (restore) foreach (m[i]) m[i] = ck[i]; end
 always_ff @(posedge clk) if (rst) foreach (map[i]) map[i] <= i; else map <= m;
endmodule

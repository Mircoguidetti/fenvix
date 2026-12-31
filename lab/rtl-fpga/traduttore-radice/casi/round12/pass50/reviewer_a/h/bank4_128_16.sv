typedef struct packed {logic v; logic [2:0] a; logic [4:0] d;} e_t;
module t #(parameter R=4,C=128,P=16)(input clk, input [P-1:0][$clog2(R)-1:0] r, input [P-1:0] we, input [P-1:0][$clog2(C)-1:0] k, input [P-1:0][4:0] d, output e_t [C-1:0] q);
 e_t [R-1:0][C-1:0] v, n;
 always_comb begin n=v; for (int i=0;i<P;i++) if (we[i]) begin n[r[i]][k[i]].v = 1; n[r[i]][k[i]].d = d[i]; if (n[r[i]][k[i]].a != 0) n[r[i]][k[i]].a -= 1; end end
 always_ff @(posedge clk) v<=n; assign q = v[r[0]];
endmodule

typedef struct packed {logic v; logic [2:0] a; logic [4:0] d;} e_t;
module t #(parameter R=3,C=128)(input clk, input [1:0] r, input [C-1:0] we, input [C-1:0][$clog2(C)-1:0] k, input [C-1:0][4:0] d, output e_t [C-1:0] q);
 e_t [R-1:0][C-1:0] v, n;
 always_comb begin n=v; for (int i=0;i<C;i++) if (we[i]) begin n[r][k[i]].v = 1; n[r][k[i]].d = d[i]; if (n[r][k[i]].a != 0) n[r][k[i]].a -= 1; end end
 always_ff @(posedge clk) v<=n; assign q = v[r];
endmodule

module t #(parameter R=5,C=128,W=6)(input clk, input [2:0] r, rr, input [C-1:0] we, input [C-1:0][2:0] k, input [C-1:0] d, output logic [C-1:0][W-1:0] q, output logic [C-1:0] b);
 logic [R-1:0][C-1:0][W-1:0] v;
 always_ff @(posedge clk) begin for (int i=0;i<C;i++) if (we[i]) v[r][i][k[i]] <= d[i]; for (int i=0;i<C;i++) begin q[i] <= v[rr][i]; b[i] <= v[rr][i][k[i]]; end end
endmodule

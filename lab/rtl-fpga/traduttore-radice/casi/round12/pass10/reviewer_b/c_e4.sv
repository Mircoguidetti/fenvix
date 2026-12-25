module e4 #(parameter N=5)(input clk, rst, input [N-1:0] i, output logic [N-1:0] o, output logic [2**N-1:0] dec, output logic [N:0] tree, output logic [N*N-1:0] tr);
 wire [N:0][N-1:0] st; assign st[0]=i; for (genvar g=0; g<N; g++) begin : lv if (g%2) begin : odd assign st[g+1] = {st[g][0], st[g][N-1:1]} ^ N'(g); end else begin : ev assign st[g+1] = st[g] + N'(g*3); end end assign o = st[N];
 assign dec = (2**N)'(1) << i; always_comb begin tree=0; for (int k=0;k<N;k++) tree += (N+1)'(i[k]); end for (genvar g=0;g<N;g++) for (genvar h=0;h<N;h++) assign tr[g*N+h] = st[h][g]; endmodule

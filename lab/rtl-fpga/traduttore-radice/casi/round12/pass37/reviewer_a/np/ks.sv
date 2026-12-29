module ks #(parameter W=32)(input logic clk, input logic [W-1:0] a,b, input logic ci, output logic [W:0] s);
 // Kogge-Stone
 localparam L=$clog2(W); logic [W-1:0] g[L+1], p[L+1]; assign g[0]=a&b; assign p[0]=a^b;
 for (genvar l=0;l<L;l++) for (genvar i=0;i<W;i++) if (i>=(1<<l)) begin assign g[l+1][i]=g[l][i]|(p[l][i]&g[l][i-(1<<l)]); assign p[l+1][i]=p[l][i]&p[l][i-(1<<l)]; end else begin assign g[l+1][i]=g[l][i]|(p[l][i]&ci); assign p[l+1][i]=1'b0; end
 logic [W:0] c; assign c={g[L],ci}; always_ff @(posedge clk) s<={c[W],p[0]^c[W-1:0]};
endmodule

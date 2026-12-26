module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [299:0] v; always_comb begin v={w,w,w,w,w,w,w,w,w,a,b[3:0]}; v[{a}+:33]=33'h1_5555_aaaa; y=v[{b}+:40]; end logic [299:0] u; always_comb begin u={w,w,w,w,w,w,w,w,w,a,b[3:0]}; for(int k=0;k<33;k++) u[a+k]=k==32?1'b1:1'(32'h5555aaaa>>k); r=40'(u>>b); end

endmodule

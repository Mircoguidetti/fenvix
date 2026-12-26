module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [3:0][7:0] m; always_comb begin m=w; m[i[1:0]][j]=a[0]; m[2:1]={b,a}; y={m,m[3:2],m[i[1:0]][6:3]}; end
logic [31:0] n; logic [7:0] q; always_comb begin n=w; n[i[1:0]*8+j]=a[0]; n[23:8]={b,a}; q=n>>(8*i[1:0]); r={n,n[31:16],q[6:3]}; end

endmodule

module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] m[4][2]; logic [7:0] n[8]; always_ff @(posedge clk) begin m[i[1:0]][j[0]]<=a; m[j[1:0]][i[0]]<=b; if (a[0]) for(int k=0;k<4;k++) m[k][1]<=k; end always_ff @(posedge clk) begin n[{i[1:0],j[0]}]=a; n[{j[1:0],i[0]}]=b; if(a[0]) for(int k=0;k<4;k++) n[k*2+1]=k; end always_ff @(negedge clk) begin y<=m[w[1:0]][w[2]]; r<=n[{w[1:0],w[2]}]; end

endmodule

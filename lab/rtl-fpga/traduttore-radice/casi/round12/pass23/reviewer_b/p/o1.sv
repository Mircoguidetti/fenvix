module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [95:0] m[8]; logic [95:0] n[8]; always_ff @(posedge clk) begin for(int k=0;k<4;k++) if(a[k]) m[i+k[1:0]]<={w,w,w+k}; if(a[7]) m[j][40+:8]<=b; if(a[6]) m[j]<='1; for(int k=0;k<2;k++) m[k][k*32+:32]<=w^k; end
always_ff @(posedge clk) begin for(int k=0;k<4;k++) if(a[k]) n[3'(i+k)]={w,w,32'(w+k)}; if(a[7]) n[j][47:40]=b; if(a[6]) n[j]='1; n[0][31:0]=w; n[1][63:32]=w^1; end always_ff @(negedge clk) begin y<=m[i][95:32]^m[i][31:0]; r<=n[i][95:32]^n[i][31:0]; end

endmodule

module t(input clk, input ld, input [127:0] pt, key, output logic [127:0] st, output logic [3:0] rnd);
 function automatic [7:0] xt(input [7:0] a); return {a[6:0],1'b0}^(a[7]?8'h1b:0); endfunction
 function automatic [7:0] gm(input [7:0] a,b); logic [7:0] p,x; p=0; x=a; for (int i=0;i<8;i++) begin if (b[i]) p^=x; x=xt(x); end return p; endfunction
 function automatic [7:0] sb(input [7:0] a); logic [7:0] r; r=1; for (int i=7;i>=0;i--) begin r=gm(r,r); if (i!=0) r=gm(r,a); end return r^{r[6:0],r[7]}^{r[5:0],r[7:6]}^{r[4:0],r[7:5]}^{r[3:0],r[7:4]}^8'h63; endfunction
 logic [7:0] S[256]; initial for (int i=0;i<256;i++) S[i]=sb(i); logic [127:0] rk, sr, mc; 
 always_comb begin for (int c=0;c<4;c++) for (int r=0;r<4;r++) sr[127-8*(4*c+r)-:8] = S[st[127-8*(4*((c+r)%4)+r)-:8]]; for (int c=0;c<4;c++) begin logic [7:0] a0,a1,a2,a3; {a0,a1,a2,a3}=sr[127-32*c-:32]; mc[127-32*c-:32]={xt(a0)^xt(a1)^a1^a2^a3,a0^xt(a1)^xt(a2)^a2^a3,a0^a1^xt(a2)^xt(a3)^a3,xt(a0)^a0^a1^a2^xt(a3)}; end end
 always_ff @(posedge clk) if (ld) begin st<=pt^key; rk<=key; rnd<=1; end else begin st<=(rnd==10?sr:mc)^rk; rk<={rk[95:0],rk[127:96]^{S[rk[23:16]],S[rk[15:8]],S[rk[7:0]],S[rk[31:24]]}}; rnd<=rnd==10?0:rnd+1; end endmodule

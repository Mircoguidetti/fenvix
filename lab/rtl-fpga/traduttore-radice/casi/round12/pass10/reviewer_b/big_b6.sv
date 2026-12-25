module b6(input clk, input [127:0] pt, key, input st, output logic [127:0] ct, output logic dv);
 function automatic [7:0] xt(input [7:0] b); xt = {b[6:0],1'b0} ^ (b[7]?8'h1b:8'h00); endfunction
 function automatic [7:0] gm(input [7:0] a, b); logic [7:0] p, x; p=0; x=a; for (int i=0;i<8;i++) begin if (b[i]) p^=x; x=xt(x); end return p; endfunction
 function automatic [7:0] inv(input [7:0] a); logic [7:0] r, s; s=gm(a,a); r=s; for (int i=0;i<6;i++) begin s=gm(s,s); r=gm(r,s); end return r; endfunction
 function automatic [7:0] sb(input [7:0] a); logic [7:0] i; i=inv(a); return i ^ {i[6:0],i[7]} ^ {i[5:0],i[7:6]} ^ {i[4:0],i[7:5]} ^ {i[3:0],i[7:4]} ^ 8'h63; endfunction
 logic [127:0] s, k; logic [3:0] rn; logic [7:0] rc;
 logic [127:0] ss, sr, mc, nk; logic [31:0] tw;
 always_comb begin for (int i=0;i<16;i++) ss[127-8*i -: 8] = sb(s[127-8*i -: 8]);
  for (int c=0;c<4;c++) for (int r=0;r<4;r++) sr[127-8*(4*c+r) -: 8] = ss[127-8*(4*((c+r)%4)+r) -: 8];
  for (int c=0;c<4;c++) begin automatic logic [7:0] a0=sr[127-32*c -: 8], a1=sr[119-32*c -: 8], a2=sr[111-32*c -: 8], a3=sr[103-32*c -: 8];
   mc[127-32*c -: 32] = {xt(a0)^xt(a1)^a1^a2^a3, a0^xt(a1)^xt(a2)^a2^a3, a0^a1^xt(a2)^xt(a3)^a3, xt(a0)^a0^a1^a2^xt(a3)}; end
  tw = {sb(k[23:16])^rc, sb(k[15:8]), sb(k[7:0]), sb(k[31:24])}; nk[127:96]=k[127:96]^tw; nk[95:64]=k[95:64]^nk[127:96]; nk[63:32]=k[63:32]^nk[95:64]; nk[31:0]=k[31:0]^nk[63:32]; end
 always_ff @(posedge clk) begin dv<=0; if (st) begin s<=pt^key; k<=key; rn<=1; rc<=1; end else if (rn!=0) begin s<=(rn==10?sr:mc)^nk; k<=nk; rc<=xt(rc); rn<= rn==10?0:rn+1; if (rn==10) begin ct<=sr^nk; dv<=1; end end end
endmodule

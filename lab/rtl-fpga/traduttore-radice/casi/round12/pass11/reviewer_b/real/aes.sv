// top=aes clocks=clk=2
module aes(input logic clk, rst_n, start, input logic [127:0] key, pt, output logic [127:0] ct, output logic done);
 function automatic [7:0] xt(input [7:0] b); return {b[6:0],1'b0} ^ (8'h1b & {8{b[7]}}); endfunction
 function automatic [7:0] gm(input [7:0] a, b); logic [7:0] p, x; p=0; x=a; for(int i=0;i<8;i++) begin if (b[i]) p^=x; x=xt(x); end return p; endfunction
 function automatic [7:0] inv(input [7:0] a); logic [7:0] r, s; r=1; s=a; for (int i=1;i<8;i++) begin s=gm(s,s); r=gm(r,s); end return r; endfunction
 function automatic [7:0] sb(input [7:0] a); logic [7:0] i; i=inv(a); return i ^ {i[6:0],i[7]} ^ {i[5:0],i[7:6]} ^ {i[4:0],i[7:5]} ^ {i[3:0],i[7:4]} ^ 8'h63; endfunction
 logic [7:0] sbox [0:255]; initial for (int i=0;i<256;i++) sbox[i]=sb(8'(i));
 logic [127:0] st, rk; logic [3:0] rnd; logic [7:0] rcon; logic busy;
 logic [15:0][7:0] s, sr, mc; logic [3:0][31:0] k, kn; logic [31:0] t;
 always_comb begin s=st; for (int c=0;c<4;c++) for (int r=0;r<4;r++) sr[15-(4*c+r)] = sbox[s[15-(4*((c+r)%4)+r)]];
  for (int c=0;c<4;c++) begin logic [7:0] a0,a1,a2,a3; a0=sr[15-4*c]; a1=sr[14-4*c]; a2=sr[13-4*c]; a3=sr[12-4*c];
   mc[15-4*c]=xt(a0)^xt(a1)^a1^a2^a3; mc[14-4*c]=a0^xt(a1)^xt(a2)^a2^a3; mc[13-4*c]=a0^a1^xt(a2)^xt(a3)^a3; mc[12-4*c]=xt(a0)^a0^a1^a2^xt(a3); end
  k=rk; t={k[0][23:0],k[0][31:24]}; for (int i=0;i<4;i++) t[8*i+:8]=sbox[t[8*i+:8]]; t[31:24]^=rcon; kn[3]=k[3]^t; kn[2]=k[2]^kn[3]; kn[1]=k[1]^kn[2]; kn[0]=k[0]^kn[1]; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin busy<=0; done<=0; st<=0; rk<=0; rnd<=0; rcon<=1; ct<=0; end else begin done<=0;
  if (start && !busy) begin st<=pt^key; rk<=key; rnd<=1; rcon<=1; busy<=1; end
  else if (busy) begin rk<=kn; rcon<=xt(rcon); rnd<=rnd+1; if (rnd==10) begin ct<=sr^kn; done<=1; busy<=0; end else st<=mc^kn; end end
endmodule

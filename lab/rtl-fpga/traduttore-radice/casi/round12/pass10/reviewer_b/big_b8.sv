module b8(input clk, rst, input v, input [7:0] c, output logic [31:0] crc32, output logic [15:0] ccitt, output logic [63:0] h, output logic [255:0] dig);
 function automatic [31:0] nx(input [31:0] cr, input [7:0] d); logic [31:0] t; t=cr^{24'd0,d}; for (int i=0;i<8;i++) t = t[0] ? (t>>1)^32'hEDB88320 : t>>1; return t; endfunction
 always_ff @(posedge clk) if (rst) begin crc32<='1; ccitt<='1; h<=64'hcbf29ce484222325; end else if (v) begin crc32<=nx(crc32,c); h<=(h^{56'd0,c})*64'h100000001b3; ccitt <= ({ccitt[7:0],ccitt[15:8]}^{8'd0,c}) ^ 16'((({ccitt[7:0],ccitt[15:8]}^{8'd0,c})&16'hff)>>4); end
 // SHA-256 rounds, 8 per clock
 logic [31:0] w [16]; logic [31:0] s [8]; logic [5:0] rd;
 function automatic [31:0] rr(input [31:0] x, input int n); return (x>>n)|(x<<(32-n)); endfunction
 always_ff @(posedge clk) begin automatic logic [31:0] a[8]; automatic logic [31:0] ww[16]; automatic logic [31:0] t1,t2,nw; a=s; ww=w;
  for (int i=0;i<8;i++) begin t1=a[7]+(rr(a[4],6)^rr(a[4],11)^rr(a[4],25))+((a[4]&a[5])^(~a[4]&a[6]))+32'(rd+i)*32'h9e3779b9+ww[0]; t2=(rr(a[0],2)^rr(a[0],13)^rr(a[0],22))+((a[0]&a[1])^(a[0]&a[2])^(a[1]&a[2]));
   nw=(rr(ww[14],17)^rr(ww[14],19)^(ww[14]>>10))+ww[9]+(rr(ww[1],7)^rr(ww[1],18)^(ww[1]>>3))+ww[0]; for (int k=0;k<15;k++) ww[k]=ww[k+1]; ww[15]=nw;
   for (int k=7;k>0;k--) a[k]=a[k-1]; a[4]+=t1; a[0]=t1+t2; end
  if (rst) begin rd<=0; for (int k=0;k<8;k++) s[k]<=32'(k)*32'h6a09e667; end else if (v) begin ww[c[3:0]]^={4{c}}; s<=a; w<=ww; rd<=rd+8; end end
 assign dig={s[0],s[1],s[2],s[3],s[4],s[5],s[6],s[7]};
endmodule

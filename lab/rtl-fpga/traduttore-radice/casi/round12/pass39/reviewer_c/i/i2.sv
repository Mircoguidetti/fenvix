// crc32 over 128b, hamming secded, bit reverse, scrambler
module i2(input clk, input rst, input [127:0] d, input v, input [6:0] fl, output logic [31:0] crc, output logic [71:0] cw, output logic [63:0] dc, output logic [1:0] er, output [127:0] sc);
 function automatic [31:0] cr(input [31:0] c, input [127:0] x); cr=c; for (int i=127;i>=0;i--) cr={cr[30:0],1'b0}^((cr[31]^x[i])?32'h04C11DB7:32'h0); endfunction
 always_ff @(posedge clk) if (rst) crc<='1; else if (v) crc<=cr(crc,d);
 function automatic logic [71:0] en(input logic [63:0] x); logic [70:0] h; int k; h='0; k=0; for (int i=1;i<72;i++) if ((i&(i-1))!=0) begin h[i-1]=x[k]; k++; end for (int p=0;p<7;p++) for (int i=1;i<72;i++) if (i[p] && i!=(1<<p)) h[(1<<p)-1]^=h[i-1]; en={^h,h}; endfunction
 always_ff @(posedge clk) cw<=en(d[63:0])^(72'(v)<<fl);
 logic [6:0] sy; logic [70:0] fx; always_comb begin sy='0; for (int i=1;i<72;i++) if (cw[i-1]) sy^=7'(i); fx=cw[70:0]; if (^cw && sy!=0 && sy<72) fx[sy-1]=~fx[sy-1]; er={~^cw & |sy, ^cw}; dc='0; begin int k; k=0; for (int i=1;i<72;i++) if ((i&(i-1))!=0) begin dc[k]=fx[i-1]; k++; end end end
 logic [57:0] st; logic [127:0] so; always_comb begin automatic logic [57:0] s=st; for (int i=0;i<128;i++) begin so[i]=d[i]^s[57]^s[38]; s={s[56:0],so[i]}; end end always_ff @(posedge clk) if (rst) st<='1; else if (v) for (int i=0;i<58;i++) st[i]<=so[127-i]; assign sc=so;
endmodule

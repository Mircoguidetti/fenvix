module t(input clk, input rst, input start, input [511:0] blk, output logic [255:0] dig, output logic done);
 function automatic [31:0] rr(input [31:0] x, input int n); return (x>>n)|(x<<(32-n)); endfunction
 localparam logic [31:0] K[0:15]='{32'h428a2f98,32'h71374491,32'hb5c0fbcf,32'he9b5dba5,32'h3956c25b,32'h59f111f1,32'h923f82a4,32'hab1c5ed5,32'hd807aa98,32'h12835b01,32'h243185be,32'h550c7dc3,32'h72be5d74,32'h80deb1fe,32'h9bdc06a7,32'hc19bf174};
 logic [31:0] w[0:15]; logic [31:0] a,b,c,d,e,f,g,h,t1,t2; logic [5:0] i; logic run;
 always_comb begin t1=h+(rr(e,6)^rr(e,11)^rr(e,25))+((e&f)^(~e&g))+K[i[3:0]]+w[0]; t2=(rr(a,2)^rr(a,13)^rr(a,22))+((a&b)^(a&c)^(b&c)); end
 always_ff @(posedge clk) if (rst) begin run<=0; done<=0; i<=0; {a,b,c,d,e,f,g,h}<=0; end else if (start&&!run) begin run<=1; done<=0; i<=0; for(int k=0;k<16;k++) w[k]<=blk[511-32*k-:32]; {a,b,c,d,e,f,g,h}<=256'h6a09e667bb67ae853c6ef372a54ff53a510e527f9b05688c1f83d9ab5be0cd19; end
 else if (run) begin {a,b,c,d,e,f,g,h}<={t1+t2,a,b,c,d+t1,e,f,g}; for(int k=0;k<15;k++) w[k]<=w[k+1]; w[15]<=w[0]+w[9]+(rr(w[1],7)^rr(w[1],18)^(w[1]>>3))+(rr(w[14],17)^rr(w[14],19)^(w[14]>>10)); i<=i+1; if(&i) begin run<=0; done<=1; end end
 assign dig={a,b,c,d,e,f,g,h}; endmodule

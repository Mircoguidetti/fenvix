module s7(input clk, input [511:0] blk, input [255:0] iv, output logic [255:0] h);
 function automatic [31:0] rr(input [31:0] x, input int n); return (x >> n) | (x << (32-n)); endfunction
 logic [31:0] w[64]; logic [31:0] a,b,c,d,e,f,g,hh,t1,t2; logic [255:0] o;
 always_comb begin for (int i=0;i<16;i++) w[i] = blk[32*i+:32]; for (int i=16;i<64;i++) w[i] = w[i-16] + (rr(w[i-15],7)^rr(w[i-15],18)^(w[i-15]>>3)) + w[i-7] + (rr(w[i-2],17)^rr(w[i-2],19)^(w[i-2]>>10));
  {a,b,c,d,e,f,g,hh} = iv; for (int i=0;i<64;i++) begin t1 = hh + (rr(e,6)^rr(e,11)^rr(e,25)) + ((e&f)^(~e&g)) + w[i] + 32'h9e3779b9*i; t2 = (rr(a,2)^rr(a,13)^rr(a,22)) + ((a&b)^(a&c)^(b&c)); hh=g; g=f; f=e; e=d+t1; d=c; c=b; b=a; a=t1+t2; end o = iv + {a,b,c,d,e,f,g,hh}; end
 always_ff @(posedge clk) h <= o;
endmodule

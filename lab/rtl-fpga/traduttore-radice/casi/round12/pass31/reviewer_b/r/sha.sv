module sha(input clk, input rst, input go, input [31:0] w, output logic [255:0] h, output logic busy); 
 localparam logic [31:0] K[0:7]='{32'h428a2f98,32'h71374491,32'hb5c0fbcf,32'he9b5dba5,32'h3956c25b,32'h59f111f1,32'h923f82a4,32'hab1c5ed5};
 function automatic logic [31:0] rr(input logic [31:0] x, input int n); return (x>>n)|(x<<(32-n)); endfunction
 function automatic logic [31:0] S1(input logic [31:0] e); return rr(e,6)^rr(e,11)^rr(e,25); endfunction
 function automatic logic [31:0] S0(input logic [31:0] a); return rr(a,2)^rr(a,13)^rr(a,22); endfunction
 logic [31:0] a,b,c,d,e,f,g,hh; logic [2:0] i; wire [31:0] t1=hh+S1(e)+((e&f)^(~e&g))+K[i]+w; wire [31:0] t2=S0(a)+((a&b)^(a&c)^(b&c));
 always_ff @(posedge clk) if(rst) begin busy<=0; i<=0; {a,b,c,d,e,f,g,hh}<=256'h6a09e667bb67ae853c6ef372a54ff53a510e527f9b05688c1f83d9ab5be0cd19; end else if(go|busy) begin busy<= i!=7; i<=i+1; {a,b,c,d,e,f,g,hh}<={t1+t2,a,b,c,d+t1,e,f,g}; end
 assign h={a,b,c,d,e,f,g,hh};
endmodule

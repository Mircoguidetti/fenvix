module h2 #(parameter N=16)(input clk, input [127:0] s, k, output logic [127:0] y);
 function automatic logic [7:0] xt(input logic [7:0] a); return {a[6:0],1'b0} ^ (a[7]?8'h1b:8'h0); endfunction
 function automatic logic [7:0] mul(input logic [7:0] a,b); logic [7:0] p,t; p=0; t=a; for (int i=0;i<8;i++) begin if (b[i]) p^=t; t=xt(t); end return p; endfunction
 function automatic logic [7:0] sb(input logic [7:0] a); logic [7:0] t,q; t=a; q=1; for (int i=0;i<7;i++) begin t=mul(t,t); q=mul(q,t); end return q ^ {q[6:0],q[7]} ^ {q[5:0],q[7:6]} ^ {q[4:0],q[7:5]} ^ {q[3:0],q[7:4]} ^ 8'h63; endfunction
 always_ff @(posedge clk) for (int i=0;i<N;i++) y[i*8+:8] <= sb(s[i*8+:8]) ^ k[i*8+:8];
endmodule

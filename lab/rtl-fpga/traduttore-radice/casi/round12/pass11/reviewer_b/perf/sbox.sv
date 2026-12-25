// top=t
module t(input clk, input [63:0] d, input [47:0] k, output logic [63:0] q); // DES-like rounds
 function automatic [3:0] sb(input [2:0] n, input [5:0] x); case ({n,x[5],x[0]}) default: sb = (x[4:1]*(n+3)) ^ {x[0],x[5],n[1:0]}; 5'd3: sb=x[4:1]+7; 5'd9: sb=~x[4:1]; 5'd17: sb={x[1],x[2],x[3],x[4]}; endcase endfunction
 function automatic [31:0] f(input [31:0] r, input [47:0] k); logic [47:0] e; logic [31:0] s; for (int i=0;i<8;i++) e[6*i+:6]={r[(4*i+4)%32],r[4*i+:4],r[(4*i+31)%32]}; e^=k; for (int i=0;i<8;i++) s[4*i+:4]=sb(i[2:0],e[6*i+:6]); for (int i=0;i<32;i++) f[i]=s[(i*7+3)%32]; endfunction
 always_ff @(posedge clk) begin logic [31:0] l,r,t; logic [47:0] kk; {l,r}=d; kk=k; for (int i=0;i<16;i++) begin t=r; r=l^f(r,kk); l=t; kk={kk[40:0],kk[47:41]}; end q<={r,l}; end endmodule

// table with 3 dims, writes by two processes at disjoint columns, plus '=' temp arrays & part writes with variable
module d1(input clk,input [1:0] a,b,input [2:0] c,input we,wf,input [15:0] d,output logic [15:0] q,output logic [7:0] q2,output logic [63:0] flat);
 logic [15:0] t[3][4][2]; logic [7:0] tmp[8]; logic [63:0] f;
 always_ff @(posedge clk) begin if(we&&a<3) t[a][b][0][c[2:0]*2+:2]<=d[1:0]; if(we&&a<3) t[a][b][0][15:12]<=d[15:12]; end
 always_ff @(posedge clk) if(wf) for(int i=0;i<3;i++) t[i][b][1]<=d+16'(i);
 always_comb begin for(int i=0;i<8;i++) tmp[i]=8'(d>>i); tmp[c]=tmp[c^1]+1; tmp[3]=tmp[c]; f='0; for(int i=0;i<8;i++) f[8*i+:8]=tmp[7-i]; f[c*8+:4]=4'hA; f[7:0]^=f[15:8]; end
 always_ff @(posedge clk) begin q<=a<3?t[a][b][c[0]]:'1; q2<=tmp[c]; flat<=f; end
endmodule

// dynamic indexing of unpacked in packed in unpacked; multi-d with signed; write in for loop w/ condition of same cycle; reduction ops
module k5(input clk,input rst,input [1:0] i,j,input [2:0] k,input signed [5:0] v,input w,output logic signed [5:0] r,output logic [3:0][3:0] mm,output logic signed [9:0] s,output logic a,o,x);
 logic signed [3:0][5:0] t[4][2]; 
 always_ff @(posedge clk) if(rst) begin for(int p=0;p<4;p++) for(int q=0;q<2;q++) t[p][q]<='0; end else if(w) begin t[i][k[2]][j]<=v; if(k[1:0]==j) t[j][~k[2]][i]<=-v; end
 always_comb begin r=t[i][k[2]][j]; s=0; for(int p=0;p<4;p++) s+=$signed(t[p][k[0]][p]); for(int p=0;p<4;p++) for(int q=0;q<4;q++) mm[p][q]=t[p][0][q]>t[q][1][p]; a=&mm[i]; o=|mm[j]; x=^mm; end
endmodule

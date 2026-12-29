// 2-D tables: column writes from generate processes + row reads
module c1(input clk,input rst,input [2:0] r,input [3:0][1:0] c,input [3:0] we,input [3:0][7:0] d,output logic [7:0] q[4],output logic [31:0] row,output logic [7:0] one,input [1:0] cc);
 logic [7:0] t[6][4];
 for(genvar g=0;g<4;g++) begin:k always_ff @(posedge clk) if(we[g]) t[r%6][g]<=d[g]; always_ff @(posedge clk) q[g]<=t[c[g]+2][g]; end
 always_ff @(posedge clk) begin for(int i=0;i<4;i++) row[8*i+:8]<=t[r<6?r:0][i]; end assign one=t[{1'b1,cc[0]}][cc];
endmodule

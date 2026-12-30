module mat16(input clk,rst, input [1:0] op, input [15:0][15:0][7:0] a, output logic [15:0][15:0][7:0] y); logic [15:0][15:0][7:0] t; always_ff @(posedge clk) begin for (int i=0;i<16;i++) for(int j=0;j<16;j++) begin if (op==0) t[i][j]=a[j][i]; else if (op==1) t[i][j]=y[(i+1)%16][j]; else if (rst) t[i][j]=0; else t[i][j] = (j>0) ? t[i][j-1] ^ a[i][j] : 1; end y<=t; end
endmodule

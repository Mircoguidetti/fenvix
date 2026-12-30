module mat64(input clk,rst, input [1:0] op, input [63:0][63:0][7:0] a, output logic [63:0][63:0][7:0] y); logic [63:0][63:0][7:0] t; always_ff @(posedge clk) begin for (int i=0;i<64;i++) for(int j=0;j<64;j++) begin if (op==0) t[i][j]=a[j][i]; else if (op==1) t[i][j]=y[(i+1)%64][j]; else if (rst) t[i][j]=0; else t[i][j] = (j>0) ? t[i][j-1] ^ a[i][j] : 1; end y<=t; end
endmodule

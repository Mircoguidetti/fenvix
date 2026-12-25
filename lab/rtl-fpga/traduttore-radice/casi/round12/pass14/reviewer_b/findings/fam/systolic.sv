module t_systolic(input clk,input [3:0][7:0] a,b,output logic [31:0] o);
logic [7:0] x[5][5],y[5][5]; logic [31:0] s[4][4]; for(genvar i=0;i<4;i++) begin assign x[i][0]=a[i]; assign y[0][i]=b[i]; for(genvar j=0;j<4;j++) begin logic [7:0] p,r; always_ff @(posedge clk) begin s[i][j]<=s[i][j]+x[i][j]*y[i][j]; p<=x[i][j]; r<=y[i][j]; end assign x[i][j+1]=p; assign y[i+1][j]=r; end end assign o=s[3][3];
endmodule

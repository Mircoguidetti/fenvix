
module tf12(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [1:0][2:0] v; always_comb foreach(v[i,j]) v[i][j]=a[i*3+j]; assign y=v; assign e=a[5:0]; endmodule 


module tf14(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [2:0] v[2]; always_comb foreach(v[i]) foreach(v[i][j]) v[i][j]=a[i*3+j]; assign y={v[1],v[0]}; assign e=a[5:0]; endmodule 

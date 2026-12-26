
module tf2(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:-4] v; always_comb foreach(v[i]) v[i]=a[i+4]; assign y=v; assign e=a[7:0]; endmodule 


module tf1(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0] v[-2:2]; always_comb foreach(v[i]) v[i]=4'(i+5); assign y={v[-2],v[-1],v[0],v[1],v[2]}; assign e=20'h34567; endmodule 

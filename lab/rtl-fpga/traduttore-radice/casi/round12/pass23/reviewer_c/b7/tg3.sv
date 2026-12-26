
module tg3(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [69:0] v; assign v=$signed(a[7:0]); always_comb if(v inside {[-70'sd5:70'sd9]}) y=1; else y=0; assign e=a[7:0]<=9||a[7:0]>=8'hfb; endmodule 

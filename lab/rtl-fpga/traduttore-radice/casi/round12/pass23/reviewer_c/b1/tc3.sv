
module tc3(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; assign s=a; always_comb if(s inside {[-8'sd4:8'sd4]}) y=1; else y=0; assign e=(a[7:0]<=4||a[7:0]>=8'hfc); endmodule 

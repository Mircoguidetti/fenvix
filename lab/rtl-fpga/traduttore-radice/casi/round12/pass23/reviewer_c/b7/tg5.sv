
module tg5(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; assign s=a; always_comb if(s inside {[-8'sd128:-8'sd100],[8'sd100:8'sd127]}) y=1; else y=0; assign e=a[7:0]>=8'd100&&a[7:0]<=8'd156; endmodule 

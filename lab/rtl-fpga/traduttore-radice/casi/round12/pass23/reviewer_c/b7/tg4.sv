
module tg4(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; assign s=a; always_comb if(s inside {[-10:-1]}) y=1; else if(s inside {[0:9]}) y=2; else y=3; assign e=a[7:0]>=8'hf6?1:a[7:0]<=9?2:3; endmodule 

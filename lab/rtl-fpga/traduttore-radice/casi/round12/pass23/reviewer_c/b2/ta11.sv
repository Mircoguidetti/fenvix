
module ta11(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; assign s=a; always_comb unique case(1'b1) (s inside {[-10:10]}): y=1; (s>10): y=2; default y=3; endcase always_comb if(s>=-10&&s<=10) e=1; else if(s>10) e=2; else e=3; endmodule 

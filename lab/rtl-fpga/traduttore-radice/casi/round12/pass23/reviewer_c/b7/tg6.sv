
module tg6(input clk, en, input [15:0] a, b, output logic [63:0] y, e); int cnt; assign cnt=$signed(a[7:0]); always_comb case(1) cnt inside {[-3:3]}: y=1; default: y=0; endcase assign e=a[7:0]<=3||a[7:0]>=253; endmodule 

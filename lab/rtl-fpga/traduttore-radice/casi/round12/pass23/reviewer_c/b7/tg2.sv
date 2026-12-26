
module tg2(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [69:0] v; assign v={b,b,b,b,a[5:0]}; always_comb if(v inside {[70'd5:70'h3fffffffff],70'd1}) y=1; else y=0; assign e=(v>=5&&v<=70'h3fffffffff)||v==1; endmodule 

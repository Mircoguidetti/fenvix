module t(input clk, input [7:0] a, output logic [15:0] y);
 assign y = {>>{a,{<<1{a}}}};
endmodule

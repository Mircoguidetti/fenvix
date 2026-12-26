// t - clk=2
module t(input clk,input en,input d,output q,output [7:0] tap); reg [4095:0] s; always @(posedge clk) if(en) s<={s[4094:0],d}; assign q=s[4095]; assign tap=s[100+:8]; endmodule
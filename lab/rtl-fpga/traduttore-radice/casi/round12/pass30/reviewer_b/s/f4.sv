// t - clk=2
module t(input clk, input [2:0] f3, input [7:0] a, output reg [7:0] r, output o); reg tk; always @(*) case(f3) 0:tk=a[0]; 1:tk=a[1]; 4:tk=a[2]; 5:tk=a[3]; 6:tk=a[4]; 7:tk=a[5]; 2,3:tk=0; endcase wire g=clk&tk; always @(posedge clk) if(tk) r<=a; assign o=g; endmodule

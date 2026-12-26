// t - clk=2
module t(input clk, input [2:0] f3, input [7:0] a,b, input [7:0] d, output reg tk, output reg [7:0] pc); always @(*) case(f3) 0:tk=a==b; 1:tk=a!=b; 4:tk=$signed(a)<$signed(b); 5:tk=$signed(a)>=$signed(b); 6:tk=a<b; 7:tk=a>=b; 2,3:tk=0; endcase wire ft; assign ft=tk&d[0]; always @(posedge clk) pc<=ft?pc+d:pc+4; endmodule

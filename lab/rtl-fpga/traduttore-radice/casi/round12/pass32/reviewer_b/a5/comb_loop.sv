module comb_loop(input clk, input [7:0] a,b, input ci, output [7:0] s, output co); wire [8:0] c; assign c[0]=ci; assign c[8:1]=(a&b)|(c[7:0]&(a|b)); assign s=a^b^c[7:0], co=c[8]; endmodule

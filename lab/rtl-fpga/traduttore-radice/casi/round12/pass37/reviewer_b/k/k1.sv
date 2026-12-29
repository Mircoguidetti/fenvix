module c1_(input [7:0] i,output [7:0] o); assign o=i+1; endmodule
module c2_(input [7:0] i[2],output [7:0] o); assign o=i[0]-i[1]; endmodule
module k1(input clk,input [7:0] a[7:0],input [7:0] b[0:7],output [7:0] o1[3:0],output [7:0] o2[0:3],output [3:0][7:0] o3,output [7:0] o4[4]);
 c1_ u1[3:0](.i(a[4:1]),.o(o1)); c1_ u2[0:3](.i(b[2:5]),.o(o2)); c1_ u3[0:3](.i(a[7:4]),.o(o3)); c1_ u4[3:0](.i(b[1:4]),.o(o4));
endmodule

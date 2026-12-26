module c #(parameter S="AB", parameter [23:0] T="AB")(output [63:0] o,o1,b); assign o={S,"C"}; assign o1=T; assign b=$bits(S); endmodule
module t(input clk, output [63:0] y,e,y1,e1,y2,e2,y3,e3,y4,e4,y5,e5); c u(y,y1,y2); assign e="ABC"; assign e1="AB"; assign e2=16; c #("WXYZ","") v(y3,y4,y5); assign e3="WXYZC"; assign e4=0; assign e5=32; endmodule

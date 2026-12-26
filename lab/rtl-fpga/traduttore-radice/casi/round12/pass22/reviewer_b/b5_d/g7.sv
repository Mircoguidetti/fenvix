module c #(parameter P=8'd5)(output [31:0] o,b); assign o=~P; assign b={P,1'b1}; endmodule
module t(input clk, input a, output [31:0] y,e,y1,e1,y2,e2,y3,e3); localparam logic [3:0] V=5; c #(V) u(y,y1); assign e=~32'd5; assign e1='hb; c #(.P(5)) v(y2,y3); assign e2=~5; assign e3='hb; endmodule

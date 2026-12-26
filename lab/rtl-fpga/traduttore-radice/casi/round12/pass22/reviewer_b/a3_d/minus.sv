module c #(parameter int P=255)(output [31:0] o); assign o=P; endmodule
module c2 #(parameter logic signed [15:0] P=255, parameter byte Q=0)(output [31:0] o); assign o={P,Q}; endmodule
module t(input clk, input [31:0] a, output [31:0] y,e,y1,e1,y2,e2,y3,e3);
c #(-8'sd1) u(y); assign e=-1; c2 #(8'(-1)) u1(y1); assign e1={16'hffff,8'd0}; localparam byte M=-1; c #(M) u2(y2); assign e2=-1; c #(byte'(8'hff)) u3(y3); assign e3=-1;
endmodule

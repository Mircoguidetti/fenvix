module c #(parameter int P=255)(output [31:0] o); assign o=P; endmodule
module d #(parameter logic signed [7:0] Q=0)(output [31:0] o); c #(.P(Q)) u(o); endmodule
module t(input clk, output [31:0] y,e,y1,e1); d #(-1) u(y); d #(5) v(y1); assign e=-1; assign e1=5; endmodule

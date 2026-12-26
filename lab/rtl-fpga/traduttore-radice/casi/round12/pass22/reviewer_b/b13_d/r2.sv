module c #(parameter P=0, parameter [63:0] Q={P,P}, parameter R={P,P})(output [63:0] o,o1,o2); assign o=P; assign o1=Q; assign o2=R; endmodule
module t(input clk, output [63:0] y,e,y1,e1,y2,e2); parameter A=5; localparam B=6; c #(.P({A,B})) u(y,,); assign e={32'd5,32'd6}; c #(7) v(,y1,y2); assign e1={32'd7,32'd7}; assign e2=e1; endmodule

module c #(parameter P=21)(output [63:0] o, output m); assign o={P,4'd1}; assign m=P*0-1<0; endmodule
module t(input clk, output [63:0] y,e, output y1,e1); localparam logic [7:0] W=12; c #(.P(8'(W+4'd9))) u(y,y1); assign e={8'd21,4'd1}; assign e1=0; endmodule

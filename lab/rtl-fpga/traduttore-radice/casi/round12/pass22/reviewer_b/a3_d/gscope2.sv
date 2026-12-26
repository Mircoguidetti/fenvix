package pk; localparam logic [7:0] B=8'hf0; typedef enum logic [3:0] {X=4'd9} en; endpackage
module c #(parameter logic [15:0] L=0)(output [31:0] o); assign o=L; endmodule
module t import pk::*; (input clk, input [31:0] a, output [31:0] y,e,y1,e1);
c #(B+8'h20) u(y); assign e='h110; c #(X+4'd9) u1(y1); assign e1=18;
endmodule

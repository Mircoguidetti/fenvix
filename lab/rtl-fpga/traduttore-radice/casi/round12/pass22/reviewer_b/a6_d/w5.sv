module c #(parameter logic [7:0] P [2]='{0,0}, parameter type T=logic [3:0], parameter T Q=0)(output [31:0] o); assign o={P[0],P[1],8'(Q)}; endmodule
module t(input clk, input [7:0] a, output [31:0] y,e,y1,e1,y2,e2);
localparam logic [3:0] W=4'd12; localparam logic [3:0] K[2]='{12,8}; localparam int unsigned U=3;
c #(.P('{W+4'd8,W}),.T(logic [7:0]),.Q(W+4'd8)) u(y); assign e={8'd20,8'd12,8'd20}; c #(.P('{K[0]+K[1],-W}),.T(logic [7:0]),.Q(~W)) u1(y1); assign e1={8'd20,8'hf4,8'hf3};
c #(.P('{2{K[0]+K[1]}}),.T(logic [7:0]),.Q(U-4)) u2(y2); assign e2={8'd20,8'd20,8'hff};
endmodule

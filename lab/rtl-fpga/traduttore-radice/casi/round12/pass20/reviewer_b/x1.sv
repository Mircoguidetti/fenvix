module kw #(parameter logic [31:0] P=0)(output [31:0] o); assign o=P; endmodule
module hst(input a, output [31:0] q); wire [31:0] z; assign q=z; endmodule
module t_x1(input a, output [31:0] y1,e1); hst h(a,y1); bind hst kw #(.P(~8'h0f)) k(.o(z)); assign e1=32'hfffffff0; endmodule
module t_x2(output [63:0] y1,e1); kw #(~8'h0f) k[1:0](y1); assign e1={2{32'hfffffff0}}; endmodule
module mid #(parameter logic [7:0] A=8'h0f)(output [31:0] q); kw #(.P(~A)) k(q); endmodule
module t_x3(output [31:0] y1,e1); mid m(y1); assign e1=32'hfffffff0; endmodule
module mid2 #(parameter bit [7:0] A=8'h0f, parameter bit [7:0] B=A+8'd1)(output [31:0] q); for(genvar i=0;i<1;i++) begin:g if(A>3) begin:h kw #(.P(A-B)) k(q); end end endmodule
module t_x4(output [31:0] y1,e1); mid2 m(y1); assign e1=32'hffffffff; endmodule
module t_x5(output [31:0] y1,e1); kw #(.P($bits(e1)-8'd33)) k(y1); assign e1=32'hffffffff; endmodule
module t_x6(output [31:0] y1,e1); typedef logic [7:0] b_t; kw #(.P(~b_t'(15))) k(y1); assign e1=32'hfffffff0; endmodule
module t_x7(output [31:0] y1,e1); kw #(.P(~8'(15))) k(y1); assign e1=32'hfffffff0; endmodule
module t_x8(output [31:0] y1,e1); kw #(.P(-1'b1)) k(y1); assign e1=32'hffffffff; endmodule
module t_x9(output [31:0] y1,e1); kw #(.P(~{4{1'b1}})) k(y1); assign e1=32'hfffffff0; endmodule
module t_xa(output [31:0] y1,e1); localparam bit [3:0] L=3; kw #(.P(1'b1<<L)) k(y1); assign e1=8; endmodule
module t_xb(output [31:0] y1,e1); kw #(.P(1'b1<<3)) k(y1); assign e1=8; endmodule
module t_xc(output [31:0] y1,e1); kw #(.P(4'd8**2)) k(y1); assign e1=64; endmodule
module t_xd(output [31:0] y1,e1); localparam bit EN=1; kw #(.P(EN?~8'h0f:8'h0)) k(y1); assign e1=32'hfffffff0; endmodule
module t_xe(output [31:0] y1,e1); localparam bit [7:0] K=200; kw #(.P((K+K)/2)) k(y1); assign e1=200; endmodule
module t_xf(output [31:0] y1,e1); kw #(.P(4'hf ~^ 4'h0)) k(y1); assign e1=32'hfffffff0; endmodule
module t_xg(output [31:0] y1,e1); kw #(.P($unsigned(8'd200)+$unsigned(8'd100))) k(y1); assign e1=300; endmodule

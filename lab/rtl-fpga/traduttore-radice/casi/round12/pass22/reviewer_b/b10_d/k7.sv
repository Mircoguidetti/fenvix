module c #(parameter P=0)(input [7:0] a, output [7:0] o); assign o=a^P; endmodule
module t(input clk, input [7:0] a, output [7:0] y); if (1) begin : g typedef logic [7:0] b_t; localparam logic [7:0] B=9;  c #(.P(b_t'(B))) u(a,y); end endmodule

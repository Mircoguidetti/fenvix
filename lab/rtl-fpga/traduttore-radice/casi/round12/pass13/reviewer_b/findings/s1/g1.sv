module g1s #(parameter P=1)(output [7:0] o); assign o = {P, P}; endmodule
module g1t #(parameter P=1)(input [3:0] a, output [7:0] o); assign o = (a + P) >> 1; endmodule
module g1(input clk, input [3:0] a, output [7:0] o, p, q); localparam [3:0] A = 15; g1s #(.P(A)) u(.o(o)); g1t #(.P(A)) v(.a(a), .o(p)); g1t #(.P(A[2:0])) w(.a(a), .o(q)); endmodule

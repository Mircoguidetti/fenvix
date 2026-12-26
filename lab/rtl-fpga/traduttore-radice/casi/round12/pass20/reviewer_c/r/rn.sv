module c #(parameter logic [0:3] P = 0)(output [3:0] o); assign o = P; endmodule
module t_rn(input clk, input a, output [7:0] o); for (genvar i=0;i<2;i++) begin : g c #(.P('{1,0,0,1'(i)})) x(o[4*i +: 4]); end endmodule

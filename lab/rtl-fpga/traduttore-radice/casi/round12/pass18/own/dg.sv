module dz #(parameter V = 1)(output [7:0] o); assign o = V; endmodule
module dg #(parameter W = 4)(input clk, output [7:0] o); if (1) begin : g dz z(o); end defparam g.z.V = W; endmodule

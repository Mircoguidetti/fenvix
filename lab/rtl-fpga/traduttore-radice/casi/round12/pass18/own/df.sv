module dz #(parameter V = 1)(output [7:0] o); assign o = V; endmodule
module dm #(parameter W = 2)(output [7:0] o); dz z(o); endmodule
module df #(parameter V = 4)(input clk, output [7:0] o); dm m(o); defparam m.z.V = V; endmodule

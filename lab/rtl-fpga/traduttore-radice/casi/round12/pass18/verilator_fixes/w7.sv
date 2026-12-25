module w70 #(parameter V = 1)(output [7:0] o); assign o = V; endmodule
module w71 #(parameter V = 2)(output [7:0] o); w70 z(o); endmodule
module w7 #(parameter V = 4)(input clk, output [7:0] o, p); w71 m(o); defparam m.z.V = V; w70 z(p); defparam z.V = V + 100; endmodule

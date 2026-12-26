






module _l(input g, input [7:0] d, output logic [7:0] q); always_latch if (g) q = d; endmodule




















interface _i(input logic c, d); logic q; always_latch if (!c) q = d; modport m(input q, c); endinterface
module _u(_i.m x, output logic [7:0] o); always_ff @(posedge (x.c & x.q)) o <= o + 3; endmodule


module c15(input ca, cb, input [7:0] a, output logic [7:0] o); //C ca=2,cb=8@3
 logic t; task automatic f(output logic z); z = cb; endtask always_latch if (!ca) f(t); wire g = t & ca; always_ff @(posedge g) o <= o + 1; endmodule























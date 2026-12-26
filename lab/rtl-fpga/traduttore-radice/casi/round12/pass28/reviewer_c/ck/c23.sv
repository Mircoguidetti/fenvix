






module _l(input g, input [7:0] d, output logic [7:0] q); always_latch if (g) q = d; endmodule




















interface _i(input logic c, d); logic q; always_latch if (!c) q = d; modport m(input q, c); endinterface
module _u(_i.m x, output logic [7:0] o); always_ff @(posedge (x.c & x.q)) o <= o + 3; endmodule


















module c23(input [3:0] ck, input [7:0] a, output logic [7:0] o);
 always_ff @(posedge ck[2]) o <= a + ck; endmodule







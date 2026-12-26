






module _l(input g, input [7:0] d, output logic [7:0] q); always_latch if (g) q = d; endmodule






module c7(input ca, cb, input [7:0] a, output logic [7:0] o, p); //C ca=4,cb=6@1
 logic l; always_latch if (!ca) l = cb; wire g = ca & l; always_ff @(posedge ca iff l) o <= o + 1; always_ff @(negedge g) p <= a; endmodule












interface _i(input logic c, d); logic q; always_latch if (!c) q = d; modport m(input q, c); endinterface
module _u(_i.m x, output logic [7:0] o); always_ff @(posedge (x.c & x.q)) o <= o + 3; endmodule



























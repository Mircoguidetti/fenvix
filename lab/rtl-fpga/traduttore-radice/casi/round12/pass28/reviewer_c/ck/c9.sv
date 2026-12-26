






module _l(input g, input [7:0] d, output logic [7:0] q); always_latch if (g) q = d; endmodule










module c9(input ca, cb, input [7:0] a, output logic [7:0] o); //C ca=2,cb=8@3
 always_ff @(posedge ca) o <= $sampled(cb) ? a : o + 1; endmodule








interface _i(input logic c, d); logic q; always_latch if (!c) q = d; modport m(input q, c); endinterface
module _u(_i.m x, output logic [7:0] o); always_ff @(posedge (x.c & x.q)) o <= o + 3; endmodule



























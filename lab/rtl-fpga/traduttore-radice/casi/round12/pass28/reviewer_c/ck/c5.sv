






module _l(input g, input [7:0] d, output logic [7:0] q); always_latch if (g) q = d; endmodule


module c5(input ca, cb, input [7:0] a, output logic [7:0] o); //C ca=4,cb=6@1
 logic r; always_ff @(posedge ca or posedge cb) if (cb) r <= 0; else r <= ~r; always_ff @(posedge ca) o <= {a[6:0], r}; endmodule
















interface _i(input logic c, d); logic q; always_latch if (!c) q = d; modport m(input q, c); endinterface
module _u(_i.m x, output logic [7:0] o); always_ff @(posedge (x.c & x.q)) o <= o + 3; endmodule


































module _l(input g, input [7:0] d, output logic [7:0] q); always_latch if (g) q = d; endmodule




















interface _i(input logic c, d); logic q; always_latch if (!c) q = d; modport m(input q, c); endinterface
module _u(_i.m x, output logic [7:0] o); always_ff @(posedge (x.c & x.q)) o <= o + 3; endmodule












module c20(input ca, cb, input [7:0] a, output logic [7:0] o); //C ca=2,cb=8@3
 logic [7:0] r; always_ff @(posedge ca) r <= a; always @(edge cb) o <= r; endmodule













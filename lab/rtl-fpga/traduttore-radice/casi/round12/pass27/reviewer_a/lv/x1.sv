module x1(input ca, cb, cc, rst, en, te, input [7:0] a, b, output logic [7:0] r1, r2, r0, output logic [2:0][3:0] ln);
logic l0; always_latch if (!cb) l0 = (b[3] | cc); wire gk0 = cb & l0;
logic dv1; always_ff @(posedge ca) dv1 <= ~dv1;
always_ff @(posedge ca) r0[3:0] <= (r1 - r2); always_ff @(negedge cb iff en) r0[7:4] <= a[3:0];
always_ff @(posedge dv1) r1 <= {r1[6:0], te};
always_ff @(posedge gk0) r2[3:0] <= r2; always_ff @(negedge cb) r2[7:4] <= r1[3:0];
endmodule

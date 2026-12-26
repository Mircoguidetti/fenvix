module x3(input ca, cb, cc, rst, en, te, input [7:0] a, b, output logic [7:0] r1, r2, r0, output logic [2:0][3:0] ln);
logic l0; always_latch if (!cb) l0 = (b[3] | cc); wire gk0 = cb & l0;
logic dv1; always_ff @(posedge ca or posedge rst) if (rst) dv1 <= 0; else dv1 <= ~dv1;
always_ff @(posedge dv1) r1 <= {r1[6:0], te};
always_ff @(posedge gk0) r2 <= a; 
assign r0 = r1;
for (genvar g = 0; g < 3; g++) always_ff @(posedge gk0) if (a[2:0] < 4 && b[g]) ln[g][a[2:0]] <= a[0];
endmodule

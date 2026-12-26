//C ca=4,cb=10@3,cc=6
module c125(input ca, cb, cc, input rst, en, te, input [7:0] a, b, output logic [7:0] o0, o1, o2, o3, output o4);
logic [7:0] r0;
logic [7:0] r1;
logic [7:0] r2;
logic [7:0] m0 [4];
logic l0;
always_latch if (!cb) l0 = (b[3] | cc);
wire gk0 = cb & l0;
logic dv1;
always_ff @(posedge ca or posedge rst) if (rst) dv1 <= 0;
always_ff @(negedge cb) r2[7:4] <= r1[3:0];
logic [2:0][3:0] ln;
for (genvar g = 0;
g < 3;
g++) always_ff @(posedge gk0) if (a[2:0] < 4 && b[g]) ln[g][a[2:0]] <= a[0];
endmodule


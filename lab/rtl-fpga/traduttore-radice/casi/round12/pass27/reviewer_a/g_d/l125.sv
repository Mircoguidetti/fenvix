//C ca=4,cb=10@3,cc=6
module l125(input ca, cb, cc, input rst, en, te, input [7:0] a, b, output logic [7:0] o0, o1, o2, o3, output logic o4);
logic [7:0] r0;
logic [7:0] r1;
logic [7:0] r2;
logic [7:0] m0 [4]; always_ff @(posedge cb) if (te) m0[a[1:0]] <= b;
function automatic logic g1(input logic [7:0] x, input logic y); return ^x ^ (y & 1); endfunction
logic l0; always_latch if (!cb) l0 = (b[3] | cc); wire gk0 = cb & l0;
logic dv1; always_ff @(posedge ca or posedge rst) if (rst) dv1 <= 0; else dv1 <= ~dv1;
always_ff @(posedge ca) r0[3:0] <= (r1 - r2); always_ff @(negedge cb iff en) r0[7:4] <= a[3:0];
always_ff @(posedge dv1) r1 <= {r1[6:0], te};
always_ff @(posedge gk0) r2[3:0] <= r2; always_ff @(negedge cb) r2[7:4] <= r1[3:0];
logic [2:0][3:0] ln; for (genvar g = 0; g < 3; g++) always_ff @(posedge gk0) if (a[2:0] < 4 && b[g]) ln[g][a[2:0]] <= a[0];
assign o0 = r1; assign o1 = r0; assign o2 = ln[1]; always_comb begin o3 = b + 1; if (te) o3 = b; end always_ff @(posedge ca) o4 <= l0;
endmodule

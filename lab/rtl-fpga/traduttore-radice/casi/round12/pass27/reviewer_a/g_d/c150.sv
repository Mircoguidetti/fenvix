//C ca=6,cb=4
module c150(input ca, cb, input rst, en, te, input [7:0] a, b, output logic [7:0] o0, o1, o2, o3, output o4);
logic [7:0] r0;
logic [7:0] r1;
logic [7:0] r2;
logic [7:0] r3;
logic [7:0] m0 [4]; always_ff @(negedge ca) if (te) m0[r1[1:0]] <= r1;
function automatic logic g1(input logic [7:0] x, input logic y); return ^x ^ (y & 1); endfunction
logic l0; always_latch if (!cb) l0 = a[0]; wire gk0 = cb & l0;
logic l1; always_latch if (!cb) l1 = l0; wire gk1 = cb & l1;
always_ff @(posedge ca iff a[0] or posedge rst) if (rst) r0 <= 254; else if (b[3]) r0 <= (r1 ^ r3);
always_ff @(posedge gk0) if (te) r1 <= r1 + 1;
always_ff @(posedge ca) r2[3:0] <= r3; always_ff @(negedge ca iff g1(r0, te)) r2[7:4] <= a[3:0];
always_ff @(posedge cb iff a[0]) r3 <= {r3[6:0], (te | b[3])};
logic [2:0][3:0] ln; for (genvar g = 0; g < 3; g++) always_ff @(posedge gk0) if (a[2:0] < 4 && b[g]) ln[g][a[2:0]] <= b[3];
assign o0 = b; assign o1 = r0; assign o2 = ln[0]; always_comb begin o3 = r3; if ((te ^ te)) o3 = r3; end assign o4 = l0;
endmodule

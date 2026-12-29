//C ca=4@1,cb=6@1
module case_434570530(input ca, cb, input rst, en, te, input [7:0] a, b, output logic [7:0] o0, o1, o2, o3, output o4);
logic [7:0] r0;
logic [7:0] r1;
logic [7:0] r2;
logic [7:0] m0 [4]; always_ff @(negedge gk0) if (ca) m0[r1[1:0]] <= m0[a[1:0]];
function automatic logic g1(input logic [7:0] x, input logic y); return ^x ^ (y & 1); endfunction
logic l0; always_latch if (!ca) l0 = !a[0]; wire gk0 = ca & l0;
logic l1 = 1; always_latch if (ca & en) l1 = a[0];
always_ff @(negedge gk0) if (l1) r0 <= a + 1;
always_ff @(posedge ca or posedge rst) if (rst) r1 <= 5; else if (ca) r1 <= b;
always_ff @(negedge gk0 iff cb or posedge rst) if (rst) r2 <= 116; else if (l0) r2 <= (a[0] ? r1 : r1);
logic [2:0][3:0] ln; for (genvar g = 0; g < 3; g++) always_ff @(posedge cb) if (a[2:0] < 4 && b[g]) ln[g][a[2:0]] <= g1(a, l1);
assign o0 = {r1[6:0], g1(r0, l1)}; assign o1 = r2 + 1; assign o2 = ln[1]; always_comb begin o3 = r2; if (b[3]) o3 = r0; end assign o4 = b[3];
endmodule

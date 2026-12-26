//C ca=4@1,cb=6@1,cc=10@1
module c279(input ca, cb, cc, input rst, en, te, input [7:0] a, b, output logic [7:0] o0, o1, o2, o3, output o4);
logic [7:0] r0;
logic [7:0] r1;
logic [7:0] r2;
logic [7:0] m0 [4]; always_ff @(negedge cb) if (b[3]) m0[a[1:0]][3:0] <= r1;
function automatic logic g1(input logic [7:0] x, input logic y); return ^x ^ (y & cc); endfunction
logic sl0; always_ff @(posedge cc) sl0 <= (en & a[0]); wire mk0 = sl0 ? cc : ~cc;
logic l1; always_latch if (cc) l1 = m0[a[1:0]][4];
logic dv2; always_ff @(negedge ca or posedge rst) if (rst) dv2 <= 0; else dv2 <= ~dv2;
always_ff @(negedge dv2 iff en) if (cb) r0 <= b;
always_ff @(posedge cb) r1[3:0] <= r0; always_ff @(negedge mk0) r1[7:4] <= b[3:0];
always_ff @(posedge cc) r2 <= (cc ? b : r2);
logic [2:0][3:0] ln; for (genvar g = 0; g < 3; g++) always_ff @(posedge cc) if (a[2:0] < 4 && b[g]) ln[g][a[2:0]] <= (l1 | en);
assign o0 = r0; assign o1 = r0 + 1; assign o2 = ln[b[0]]; always_comb begin o3 = (!a[0] ? r0 : b); if (a[0]) o3 = a; end assign o4 = m0[r2[1:0]][7];
endmodule

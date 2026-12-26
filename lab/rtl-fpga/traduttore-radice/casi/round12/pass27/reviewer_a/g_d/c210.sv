//C ca=6,cb=6@1,cc=6
module c210(input ca, cb, cc, input rst, en, te, input [7:0] a, b, output logic [7:0] o0, o1, o2, o3, output o4);
logic [7:0] r0;
logic [7:0] r1;
logic [7:0] m0 [4]; always_ff @(posedge mk0) if (te) m0[a[1:0]] <= r0 + 1;
function automatic logic g1(input logic [7:0] x, input logic y); return ^x ^ (y & x[2]); endfunction
logic sl0; always_ff @(posedge ca) sl0 <= !en; wire mk0 = sl0 ? ca : 1'b0;
logic l1; always_latch if (!cc) l1 = a[6]; wire gk1 = cc & l1;
logic dv2; always_ff @(posedge cb or posedge rst) if (rst) dv2 <= 0; else dv2 <= ~dv2;
always_ff @(posedge dv2) r0[3:0] <= (a & r1); always_ff @(negedge dv2 iff dv2) r0[7:4] <= r1[3:0];
always_latch if (cc & en) r1 = b;
logic [2:0][3:0] ln; for (genvar g = 0; g < 3; g++) always_ff @(posedge mk0) if (a[2:0] < 4 && b[g]) ln[g][a[2:0]] <= l1;
assign o0 = r0; assign o1 = (b[3] ? r0 : r1); assign o2 = ln[2]; always_comb begin o3 = m0[b[1:0]]; if (l1) o3 = b; end assign o4 = a[0];
endmodule

//C ca=6,cb=4
module case_414570035(input ca, cb, input rst, en, te, input [7:0] a, b, output logic [7:0] o0, o1, o2, o3, output o4);
logic [7:0] r0;
logic [7:0] r1;
logic [7:0] r2;
logic [7:0] m0 [4]; always_ff @(posedge gk0) if (en) m0[r2[1:0]][3:0] <= r0 + 1;
function automatic logic g1(input logic [7:0] x, input logic y); return ^x ^ (y & 1); endfunction
logic l0; always_latch if (!ca) l0 = ca; wire gk0 = ca & l0;
logic dv1; always_ff @(negedge ca or posedge rst) if (rst) dv1 <= 0; else dv1 <= ~dv1;
always_ff @(posedge gk0) if (b[3]) r0 <= (b[3] ? r2 : r1);
always_ff @(posedge dv1) r1[3:0] <= b; always_ff @(negedge cb iff a[0]) r1[7:4] <= r0[3:0];
always_ff @(posedge cb) r2 <= m0[r2[1:0]];
logic [2:0][5:0] ln; for (genvar g = 0; g < 3; g++) always_ff @(posedge ca) if (a[2:0] < 6 && b[g]) ln[g][a[2:0]] <= (b[3] & en);
assign o0 = r2; assign o1 = a; assign o2 = ln[2]; always_comb begin o3 = r1; if (!b[3]) o3 = {b[6:0], b[3]}; end assign o4 = l0;
endmodule

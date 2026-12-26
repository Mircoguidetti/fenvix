//C ca=2,cb=8
module c220(input ca, cb, input rst, en, te, input [7:0] a, b, output logic [7:0] o0, o1, o2, o3, output o4);
logic [7:0] r0;
logic [7:0] r1;
logic [7:0] r2;
logic [7:0] m0 [4]; always_ff @(negedge cb) if (en) m0[r2[1:0]] <= r2;
function automatic logic g1(input logic [7:0] x, input logic y); return ^x ^ (y & x[2]); endfunction
logic l0; always_latch if (!ca) l0 = en; wire gk0 = ca & l0;
always_ff @(posedge ca) r0[3:0] <= r2; always_ff @(negedge ca iff te) r0[7:4] <= a[3:0];
always_ff @(negedge ca) r1 <= (r2 - r0);
always_ff @(posedge cb) r2[3:0] <= {r2[6:0], a[7]}; always_ff @(negedge cb) r2[7:4] <= a[3:0];
logic [2:0][5:0] ln; for (genvar g = 0; g < 3; g++) always_ff @(posedge ca) if (a[2:0] < 6 && b[g]) ln[g][a[2:0]] <= a[0];
assign o0 = (a[0] ? r1 : r0); assign o1 = r1; assign o2 = ln[0]; always_comb begin o3 = r0; if (cb) o3 = {a[6:0], r0[1]}; end assign o4 = te;
endmodule

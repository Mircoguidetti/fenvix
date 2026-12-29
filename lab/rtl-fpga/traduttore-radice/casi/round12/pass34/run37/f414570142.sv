//C ca=2,cb=10@3
module case_414570142(input ca, cb, input rst, en, te, input [7:0] a, b, output logic [7:0] o0, o1, o2, o3, output o4);
logic [7:0] r0;
logic [7:0] r1;
logic [7:0] r2;
logic [7:0] m0 [4]; always_ff @(posedge gk1) if (en) m0[r2[1:0]] <= r0;
function automatic logic g1(input logic [7:0] x, input logic y); return ^x ^ (y & 1); endfunction
logic sl0; always_ff @(posedge ca) sl0 <= b[7]; wire mk0 = sl0 ? ca : ~ca;
logic l1; always_latch if (!cb) l1 = cb; wire gk1 = cb & l1;
always_ff @(posedge mk0 or posedge rst) if (rst) r0 <= 144; else if (te) r0 <= m0[r1[1:0]];
always_ff @(posedge mk0) r1[3:0] <= m0[r2[1:0]]; always_ff @(negedge gk1) r1[7:4] <= r0[3:0];
always_ff @(posedge gk1 or posedge rst) if (rst) r2 <= 199; else if ((b[3] ^ ca)) r2 <= b;
logic [2:0][4:0] ln; for (genvar g = 0; g < 3; g++) always_ff @(posedge cb) if (a[2:0] < 5 && b[g]) ln[g][a[2:0]] <= en;
assign o0 = r1; assign o1 = r1; assign o2 = ln[2]; always_comb begin o3 = r2; if (en) o3 = m0[r0[1:0]]; end assign o4 = l1;
endmodule

//C ca=4,cb=4
module c205(input ca, cb, input rst, en, te, input [7:0] a, b, output logic [7:0] o0, o1, o2, o3, output o4);
logic [7:0] r0;
logic [7:0] r1;
logic [7:0] r2;
logic [7:0] m0 [4]; always_ff @(posedge cb) if (g1(b, en)) m0[b[1:0]] <= a;
function automatic logic g1(input logic [7:0] x, input logic y); return ^x ^ (y & 1); endfunction
wire nk0 = ~ca;
wire nk1 = ~cb;
always_ff @(negedge cb iff a[0]) if (a[0]) r0 <= r0 + 1;
always_ff @(posedge nk1) r1[3:0] <= r1; always_ff @(negedge nk1 iff te) r1[7:4] <= r0[3:0];
always_latch if (cb & a[0]) r2 = b;
logic [2:0][5:0] ln; for (genvar g = 0; g < 3; g++) always_ff @(posedge nk1) if (a[2:0] < 6 && b[g]) ln[g][a[2:0]] <= cb;
assign o0 = r1; assign o1 = r0; assign o2 = ln[1]; always_comb begin o3 = m0[a[1:0]]; if (a[0]) o3 = (b + r1); end assign o4 = te;
endmodule

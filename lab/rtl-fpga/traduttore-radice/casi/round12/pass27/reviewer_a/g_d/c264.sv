//C ca=4,cb=2
module c264(input ca, cb, input rst, en, te, input [7:0] a, b, output logic [7:0] o0, o1, o2, o3, output o4);
logic [7:0] r0;
logic [7:0] r1;
logic [7:0] r2;
logic [7:0] m0 [4]; always_ff @(posedge cb) if (m0[r2[1:0]][5]) m0[r2[1:0]][3:0] <= a;
function automatic logic g1(input logic [7:0] x, input logic y); return ^x ^ (y & cb); endfunction
wire nk0 = ~ca;
logic sl1; always_ff @(posedge ca) sl1 <= en; wire mk1 = sl1 ? ca : ~ca;
wire nk2 = ~ca;
always_ff @(posedge nk2) r0[3:0] <= {r0[6:0], a[0]}; always_ff @(negedge mk1) r0[7:4] <= r1[3:0];
always_ff @(posedge nk2 or posedge rst) if (rst) r1 <= 238; else if ((en | a[0])) r1 <= r2 + 1;
always_ff @(posedge ca) r2 <= a;
logic [2:0][3:0] ln; for (genvar g = 0; g < 3; g++) always_ff @(posedge mk1) if (a[2:0] < 4 && b[g]) ln[g][a[2:0]] <= a[0];
assign o0 = a + 1; assign o1 = (en ? r1 : r0); assign o2 = ln[0]; always_comb begin o3 = b; if (!te) o3 = (te ? r2 : b); end assign o4 = !te;
endmodule

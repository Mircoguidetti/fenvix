// big-endian numbering team (A2 style): ranges [0:N], decoders by hand, rotate/mask, tri_nlat scan latches as registers
module tri_rlmreg_p #(parameter WIDTH = 4, OFFSET = 0, INIT = 0) (input [0:1] nclk, input act, input thold_b, sg, input [OFFSET:OFFSET+WIDTH-1] scin, output [OFFSET:OFFSET+WIDTH-1] scout, input [OFFSET:OFFSET+WIDTH-1] din, output [OFFSET:OFFSET+WIDTH-1] dout);
 parameter [0:WIDTH-1] init_v = INIT; reg [0:WIDTH-1] int_dout; wire [0:WIDTH-1] dout_in; 
 always @(posedge nclk[0]) begin int_dout <= nclk[1] ? init_v : dout_in; end
 assign dout_in = ({WIDTH{sg & thold_b}} & scin) | ({WIDTH{act & ~sg & thold_b}} & din) | ({WIDTH{(~act | ~thold_b) & ~(sg & thold_b)}} & int_dout);
 assign dout = int_dout; assign scout = int_dout; endmodule
module rotmask #(parameter W = 64) (input [0:W-1] d, input [0:5] rot, mb, me, input ins, input [0:W-1] prev, output [0:W-1] o, output cr0_eq);
 wire [0:W-1] r1, r2, r3, mask; genvar i;
 assign r1 = rot[0:1] == 2'b11 ? {d[48:63], d[0:47]} : rot[0:1] == 2'b10 ? {d[32:63], d[0:31]} : rot[0:1] == 2'b01 ? {d[16:63], d[0:15]} : d;
 assign r2 = ({W{rot[2:3] == 0}} & r1) | ({W{rot[2:3] == 1}} & {r1[4:63], r1[0:3]}) | ({W{rot[2:3] == 2}} & {r1[8:63], r1[0:7]}) | ({W{rot[2:3] == 3}} & {r1[12:63], r1[0:11]});
 assign r3 = {r2, r2} >> (64 - rot[4:5]);
 generate for (i = 0; i < W; i = i + 1) begin : mk assign mask[i] = (mb <= me) ? (i >= mb && i <= me) : (i >= mb || i <= me); end endgenerate
 assign o = (r3 & mask) | (prev & ~mask & {W{ins}}); assign cr0_eq = ~|o[0:W-1]; endmodule
module be (input [0:1] nclk, input act, sg, input [0:63] d, input [0:5] rot, mb, me, input ins, input si, output [0:63] q, output so, output [0:2] cr, output [0:7] by, input [0:2] bsel, output reg [0:7][0:7] tbl, input [0:7] dec_v, input [3:10] offs, output [0:15] ea);
 wire [0:63] o, qi; wire [0:81] sin, sout; wire eq; wire [0:17] c_q;
 tri_rlmreg_p #(.WIDTH(64), .INIT(5)) r0 (.nclk(nclk), .act(act), .thold_b(1'b1), .sg(sg), .scin(sin[0:63]), .scout(sout[0:63]), .din(o), .dout(qi));
 tri_rlmreg_p #(.WIDTH(18), .OFFSET(4), .INIT(18'h2aaaa)) r1 (.nclk(nclk), .act(1'b1), .thold_b(1'b1), .sg(sg), .scin(sin[64:81]), .scout(sout[64:81]), .din({rot, mb, me}), .dout(c_q));
 assign sin = {sout[1:81], si}; assign so = sout[0];
 rotmask u (.d(d), .rot(c_q[0:5]), .mb(c_q[6:11]), .me(c_q[12:17]), .ins(ins), .prev(qi), .o(o), .cr0_eq(eq));
 assign q = qi; assign cr = {qi[0] & ~eq, ~qi[0] & ~eq, eq}; assign by = qi[bsel*8 +: 8];
 integer k; always @(posedge nclk[0]) for (k = 0; k < 8; k = k + 1) if (dec_v[k]) tbl[k] <= (k == 0) ? qi[56:63] : tbl[k-1][0:7] ^ qi[k*8 -: 8];
 assign ea = {{8{offs[3]}}, offs[3:10]} + qi[48:63];
endmodule

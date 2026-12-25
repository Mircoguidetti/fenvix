module c630000231_x1(input ck, r, en, input [1:0] d, output logic [1:0] q); wire cg; logic l; always_latch if (!ck) l = en; assign cg = ck & l; always_ff @(posedge cg or negedge r) if (!r) q <= 0; else q <= d; endmodule
module c630000231(input clk, rn, e, input [1:0] s, input [1:0] a, b, output [1:0] o_x1, output [1:0] o_q2, output [1:0] o_rm3);
 wire [1:0] x1; c630000231_x1 ux1(.ck(clk), .r(rn), .en(!e), .d(b), .q(x1));
 logic [1:0] q2 = '1; always_ff @(posedge clk) begin if (^x1) q2 <= (a & a); else if (b[0]) q2 <= q2 + 1; end
 logic [1:0] m3 [0:3]; logic [1:0] pm3; logic [1:0] rm3; always_ff @(posedge clk) begin pm3 <= pm3 + 1; if (a[0]) m3[pm3] <= x1; end always_ff @(posedge clk) rm3 <= m3[s];
 assign o_x1 = x1;
 assign o_q2 = q2;
 assign o_rm3 = rm3;
endmodule

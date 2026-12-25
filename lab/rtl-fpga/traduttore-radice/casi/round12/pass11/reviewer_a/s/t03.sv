module t03u #(parameter N = 4, parameter INV = 0)(input clk, input rst, input [N-1:0] d, input en, output logic [N-1:0] q, output logic [N-1:0] s);
 logic [N-1:0] sh [2]; wire c = INV ? ~clk : clk;
 always_ff @(posedge c or posedge rst) if (rst) begin q <= '0; sh[0] <= '1; end else if (en) begin q <= q + d; for (int i = 1; i < 2; i++) sh[i] <= sh[i-1]; sh[0] <= q; end
 always @(q or en) if (N > 8) s = q ^ d; else s = en ? sh[1] : q;
endmodule
module t03(input clk, rst, input [15:0] d, input en, output [3:0] q0, s0, output [11:0] q1, s1, output [7:0] q2, s2);
 t03u #(4) a (clk, rst, d[3:0], en, q0, s0); t03u #(12, 1) b (clk, rst, d[11:0], en, q1, s1); t03u #(8, 0) c (.clk(clk), .rst(1'b0), .d(d[15:8]), .en(1'b1), .q(q2), .s(s2));
endmodule

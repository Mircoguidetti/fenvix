//C clk=2@0,ck=10@3 rst_n
module H1 #(parameter int S = 1)(input ck, input rn, input [7:0] d, output [7:0] q);
  logic [7:0] st; logic [7:0] mem [0:3]; logic hold; logic [7:0] cfg;
  always_ff @(negedge ck or negedge rn) if (!rn) st <= S; else begin st <= st + d; mem[S & 3] = st; end
  assign hold = d[2] & rn;
  if (S > 1) begin : bg logic [7:0] x; always_comb x = st ^ mem[1]; assign q = x + {7'd0, hold}; end
  else begin : sm wire [7:0] x = ~st; assign q = x; end
endmodule
module Ll6 #(parameter W = 8, parameter type T = logic [W-1:0])(input g, input T d, output T q, output T nq); always_latch if (g) q <= d; assign nq = ~q; endmodule
module case_414520490(input clk, input ck, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [79:0] o, output [1:0] p);
wire [7:0] h1_q0, h1_q1; H1 #(3) h10(.ck(clk), .rn(rst_n), .d(a), .q(h1_q0)); H1 #(3) h11(.ck(clk), .rn(rst_n), .d(b), .q(h1_q1));
always_ff @(posedge clk) if (h10.st[0]) h11.cfg <= h10.cfg + h11.st;
logic [3:0][2:0][3:0] t2; wire [2:0] j3 = h1_q1;
always_latch if ((f & b[3])) if (j3 <= 2) t2[0][j3][1:0] = 4'({h1_q1[2:0], h10.mem[0][7:4]});
always_latch if (h1_q0[5]) if (j3 <= 2) t2[1][j3] = 4'((h10.st - a));
always_latch if (en) if (j3 <= 2) t2[2][j3] = 4'((h1_q0 | h10.st));
always_latch if (h10.mem[0][3]) if (j3 <= 2) t2[3][j3][1:0] = 4'((h10.mem[0] ^ h1_q0));
wire [7:0] w4 = {t2[2][0], t2[0][2]};
wire [7:0] w5 = {4'd0, t2[1][h1_q0[5]]};
wire [7:0] l6a, l6b; Ll6 #(.T(logic [7:0])) l6_i(~clk, h1_q1, l6a, l6b);
logic [7:0] q7; always_ff @(posedge clk) q7 <= {h11.bg.x[2:0], w4[7:4]};
assign o = {l6b, h11.bg.x, h10.st, w4, h1_q0, w5, q7, h1_q1, h10.mem[0], l6a}; assign p = {1'b0, h11.hold};
endmodule

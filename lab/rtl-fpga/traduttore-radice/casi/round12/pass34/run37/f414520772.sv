//C clk=4@0 rst_n
package P1;
  typedef enum logic [1:0] {Ap1 = 1, Bp1 = 2, Cp1 = 3} tp1; typedef struct packed {tp1 k; logic [5:0] n;} sp1;
  sp1 cur = 8'h42; int cnt = 7; logic [7:0] log [0:3];
  function automatic logic [7:0] fp1(input logic [7:0] x, input logic [7:0] y = 8'd9); fp1 = x ^ y; if (x[0]) return y; fp1 += 3; endfunction
  task tp1_put(input logic [7:0] x); log[cnt[1:0]] <= x; cnt <= cnt + 1; cur.n <= cur.n + x[5:0]; endtask
endpackage
module H6 #(parameter int S = 1)(input ck, input rn, input [7:0] d, output [7:0] q);
  logic [7:0] st = 5; logic [7:0] mem [0:3]; logic hold; logic [7:0] cfg = 8'h11;
  always_ff @(negedge ck or negedge rn) if (!rn) st <= S; else begin st <= d ^ cfg; mem[st[1:0]] <= d; end
  always_ff @(negedge ck) hold <= d[1];
  if (S > 1) begin : bg logic [7:0] x; always_comb x = st ^ mem[1]; assign q = x + {7'd0, hold}; end
  else begin : sm wire [7:0] x = ~st; assign q = x; end
endmodule
module case_414520772(input clk, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [87:0] o, output [1:0] p);
always_ff @(posedge clk) if (f) P1::tp1_put(P1::fp1({b[2:0], b[7:4]}));
logic [7:0] p1_o; always_ff @(posedge clk) p1_o <= P1::fp1(P1::log[2'(b)], (b ^ a)) + P1::cur;
wire [7:0] p1_c = P1::cur ^ P1::cnt[7:0];
wire [7:0] p1_f = P1::fp1(.y(b), .x((a ^ 8'd161)));
logic [3:0] t2 [0:3][0:1]; wire [1:0] j3 = {b[1:0], p1_f[7:4]};
always_latch if (en) if (j3 < 2 && b[1]) t2[0][j3] = 4'((b - b));
always_latch if (f) if (j3 < 2 && b[1]) t2[1][j3[0]][1:0] = 4'(a);
always_latch if (en) if (j3 < 2 && b[1]) t2[2][j3] = 4'((!f ? a : p1_o));
always_latch if (en) if (j3 < 2 && b[1]) t2[3][j3[0]][1:0] = 4'((a + p1_c));
wire [7:0] w4 = {t2[1][0], t2[3][0]};
wire [7:0] w5 = {4'd0, t2[1][f]};
wire [7:0] h6_q0, h6_q1; H6 #(3) h60(.ck(clk), .rn(rst_n), .d((en ? p1_c : w4)), .q(h6_q0)); H6 #(2) h61(.ck(clk), .rn(rst_n), .d((f ? p1_f : b)), .q(h6_q1));

logic [7:0] q7; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q7 <= 8'd201; else q7 <= (h61.bg.x ^ p1_f);
assign o = {h6_q0, h60.st, h60.mem[3], p1_c, h6_q1, p1_o, q7, p1_f, w5, h61.bg.x, w4}; assign p = {1'b0, h61.hold};
endmodule

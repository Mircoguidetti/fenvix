//C clk=4@0 rst_n
module H1 #(parameter int S = 1)(input ck, input rn, input [7:0] d, output [7:0] q);
  logic [7:0] st = 5; logic [7:0] mem [0:3]; logic hold; logic [7:0] cfg = 8'h11;
  always_ff @(posedge ck or negedge rn) if (!rn) st <= S; else begin st <= mem[d[1:0]] + 1; mem[st[1:0]] <= d; end
  always_ff @(negedge ck) hold <= d[1];
  if (S > 1) begin : bg logic [7:0] x; always_comb x = st ^ mem[1]; assign q = x + {7'd0, hold}; end
  else begin : sm wire [7:0] x = ~st; assign q = x; end
endmodule
package P2;
  typedef enum logic [1:0] {Ap2 = 0, Bp2 = 2, Cp2 = 3} tp2; typedef struct packed {tp2 k; logic [5:0] n;} sp2;
  sp2 cur = 8'h42; int cnt = 7; logic [7:0] log [0:3];
  function automatic logic [7:0] fp2(input logic [7:0] x, input logic [7:0] y = 8'd9); case (x[1:0]) 0: return x; 1: return y; default: return x - y; endcase endfunction
  task tp2_put(input logic [7:0] x); log[cnt[1:0]] <= x; cnt = cnt + 1; cur.n = cur.n + x[5:0]; endtask
endpackage
module case_1627004016(input clk, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [103:0] o, output [1:0] p);
wire [7:0] h1_q0, h1_q1; H1 #(1) h10(.ck(clk), .rn(rst_n), .d((a + a)), .q(h1_q0)); H1 #(3) h11(.ck(clk), .rn(rst_n), .d({a[0:0], a[7:4]}), .q(h1_q1));
always_ff @(negedge clk) if (f) h11.cfg <= h10.cfg + h11.st;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin P2::cnt = 0; P2::cur = '{P2::Bp2, 6'd4}; end else if (h11.hold) P2::tp2_put(P2::fp2(b));
logic [7:0] p2_o; always_ff @(posedge clk) p2_o <= P2::fp2(P2::log[2'((h1_q1 ^ a))], {a[2:0], h10.mem[3][7:4]}) + P2::cur;
wire [7:0] p2_c = P2::cur ^ P2::cnt[7:0];
wire [7:0] p2_f = P2::fp2(.y((a[7] ? h1_q0 : a)), .x(a));
logic [7:0] f3_n, f3_h, f3_o; logic [7:0] f3_v [0:3];
function logic [7:0] f3_add(input logic [7:0] x, output logic [7:0] was); was = f3_n; f3_n = f3_n + x; return f3_n ^ was; endfunction
task f3_put(input logic [1:0] i, input logic [7:0] x, inout logic [7:0] z); f3_v[i] <= x; if (x[0]) f3_v[i ^ 2'd1] <= z; z = z + x; endtask
always @(negedge clk) begin : f3_b logic [7:0] w, t; w = h1_q1; t = f3_add((p2_f & p2_o), w); f3_put(2'(w), t, w); f3_o <= w + t;  end
always_ff @(posedge clk) f3_h <= f3_n + f3_h;
logic [7:0] q4 = 8'd182; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q4 <= 8'd149; else q4 <= q4;
assign o = {f3_o, h10.mem[3], p2_o, h1_q1, h10.st, f3_n, h1_q0, f3_v[3], h11.bg.x, p2_c, f3_h, q4, p2_f}; assign p = {1'b0, h11.hold};
endmodule

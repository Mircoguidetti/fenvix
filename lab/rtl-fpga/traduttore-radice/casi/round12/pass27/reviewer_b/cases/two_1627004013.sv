//C clk=2@0,ck=10@3 rst_n
package P1;
  typedef enum logic [1:0] {Ap1 = 1, Bp1 = 2, Cp1 = 3} tp1; typedef struct packed {tp1 k; logic [5:0] n;} sp1;
  sp1 cur = 8'h42; int cnt = 7; logic [7:0] log [0:3];
  function automatic logic [7:0] fp1(input logic [7:0] x, input logic [7:0] y = 8'd9); case (x[1:0]) 0: return x; 1: return y; default: return x - y; endcase endfunction
  task automatic tp1_put(input logic [7:0] x); log[cnt[1:0]] <= x; cnt = cnt + 1; cur.n = cur.n + x[5:0]; endtask
endpackage
package P3;
  typedef enum logic [1:0] {Ap3 = 1, Bp3 = 2, Cp3 = 3} tp3; typedef struct packed {tp3 k; logic [5:0] n;} sp3;
  sp3 cur = 8'h42; int cnt; logic [7:0] log [0:3];
  function logic [7:0] fp3(input logic [7:0] x, input logic [7:0] y = 8'd9); case (x[1:0]) 0: return x; 1: return y; default: return x - y; endcase endfunction
  task tp3_put(input logic [7:0] x); log[cnt[1:0]] <= x; cnt <= cnt + 1; cur.n <= cur.n + x[5:0]; endtask
endpackage
module H4 #(parameter int S = 1)(input ck, input rn, input [7:0] d, output [7:0] q);
  logic [7:0] st; logic [7:0] mem [0:3]; logic hold; logic [7:0] cfg = 8'h11;
  always_ff @(negedge ck) if (!rn) st <= S; else begin st <= d ^ cfg; mem[S & 3] = st; end
  always_ff @(negedge ck) hold <= d[1];
  if (S > 1) begin : bg logic [7:0] x; always_comb x = st ^ mem[1]; assign q = x + {7'd0, hold}; end
  else begin : sm wire [7:0] x = ~st; assign q = x; end
endmodule
module case_1627004013(input clk, input ck, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [111:0] o, output [1:0] p);
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin P1::cnt = 0; P1::cur = '{P1::Bp1, 6'd4}; end else if (f) P1::tp1_put(P1::fp1((a - a)));
logic [7:0] p1_o; always_ff @(posedge ck) p1_o <= P1::fp1(P1::log[2'({a[3:0], b[7:4]})], b) + P1::cur;
wire [7:0] p1_c = P1::cur ^ P1::cnt[7:0];
wire [7:0] p1_f = P1::fp1(.y(a), .x((a & 8'd42)));
logic [7:0] f2_n, f2_h, f2_o; logic [7:0] f2_v [0:3];
function automatic logic [7:0] f2_add(input logic [7:0] x, output logic [7:0] was); was = f2_n; f2_n = f2_n + x; if (x[7]) return was; f2_add = f2_n; endfunction
task automatic f2_put(input logic [1:0] i, input logic [7:0] x, inout logic [7:0] z); f2_v[i] <= x; if (x[0]) f2_v[i ^ 2'd1] <= z; z = z + x; endtask
always @(posedge ck or negedge rst_n) if (!rst_n) begin f2_n = 8'd252; f2_o <= 0; foreach (f2_v[i]) f2_v[i] <= 8'(i); end else begin : f2_b logic [7:0] w, t; w = (p1_c ^ a); t = f2_add((en ? p1_o : b), w); f2_put(2'(b), t, w); f2_o <= w + t; if (f) void'(f2_add(1, w)); end
always_ff @(posedge ck) f2_h <= f2_n + f2_h;
always_ff @(posedge ck) if (en) P3::tp3_put(P3::fp3((f2_v[1] | f2_o)));
logic [7:0] p3_o; always_ff @(posedge clk) p3_o <= P3::fp3(P3::log[2'(f2_h)], p1_o) + P3::cur;
wire [7:0] p3_c = P3::cur ^ P3::cnt[7:0];
wire [7:0] p3_f = P3::fp3(.y({a[2:0], p1_c[7:4]}), .x((p1_o | p1_c)));
wire [7:0] h4_q0, h4_q1; H4 #(1) h40(.ck(ck), .rn(rst_n), .d(p3_f), .q(h4_q0)); H4 #(2) h41(.ck(ck), .rn(rst_n), .d((p1_c | p3_f)), .q(h4_q1));
always_ff @(negedge ck) if (h41.hold) h41.cfg = h40.cfg + h41.st;
logic [7:0] q5 = 8'd246; always_ff @(negedge ck or negedge rst_n) if (!rst_n) q5 <= 8'd225; else if (h41.hold) q5 <= q5;
assign o = {f2_v[1], h4_q0, h40.st, f2_o, p1_f, q5, p1_c, p1_o, h41.bg.x, p3_o, p3_f, h40.mem[1], f2_n, h4_q1}; assign p = {1'b0, h41.hold};
endmodule

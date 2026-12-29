//C clk=4@0,ck=10@3 rst_n
interface I1 #(parameter K = 1)(input logic ck, input logic rn);
  logic v; logic [7:0] d, q; logic [7:0] m [0:3]; logic [1:0] p;
  modport s(input v, d, ck, rn, output q, inout p, m, import push, import look); modport t(input q, p, output v, d);
  task automatic push(input logic [7:0] x); m[p] <= x; p <= p + K[1:0]; endtask
  function automatic logic [7:0] look(input logic [1:0] y); look = m[y] ^ {6'd0, p}; endfunction
endinterface
module I1_s(I1.s z, input logic e, output logic [7:0] y);
  always_ff @(posedge z.ck or negedge z.rn) if (!z.rn) begin z.q <= 8'd20; z.p <= 0;  end
    else begin if (z.v & e) z.push(z.d); z.q <= z.d + z.q; end
  assign y = z.q ^ z.m[2];
endmodule
module H7 #(parameter int S = 1)(input ck, input rn, input [7:0] d, output [7:0] q);
  logic [7:0] st = 5; logic [7:0] mem [0:3]; logic hold; logic [7:0] cfg = 8'h11;
  always_ff @(negedge ck) if (!rn) st <= S; else begin st <= d ^ cfg; mem[S & 3] <= st; end
  always_ff @(negedge ck) hold <= d[1];
  if (S > 1) begin : bg logic [7:0] x; always_comb x = st ^ mem[1]; assign q = x + {7'd0, hold}; end
  else begin : sm wire [7:0] x = ~st; assign q = x; end
endmodule
module case_414520805(input clk, input ck, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [111:0] o, output [2:0] p);
wire [7:0] i1_y; I1 #(3) i1(.ck(clk), .rn(rst_n)); I1_s i1_m(.z(i1), .e(f), .y(i1_y));
assign i1.v = a[7]; assign i1.d = (a & a);
logic [3:0] t2 [0:3][0:2]; wire [2:0] j3 = b;
always_latch if (a[1]) if (j3 <= 2) t2[0][j3][1:0] = 4'({i1.q[2:0], i1.q[7:4]});
always_latch if (i1_y[4]) if (j3 <= 2) t2[1][j3][1:0] = 4'((b + i1_y));
always_latch if (i1.p[0]) if (j3 <= 2) t2[2][j3[0]] = 4'((b + b));
always_latch if (i1.q[0]) if (j3 <= 2) t2[3][j3[0]] = 4'((i1_y ^ i1_y));
wire [7:0] w4 = {t2[1][0], t2[0][1]};
wire [7:0] w5 = {4'd0, t2[0][i1.p[0]]};
logic [3:0][7:0] g6_q;
for (genvar g = 0; g < 4; g++) begin : g6 logic [7:0] t; if (g[0] == 1) begin : e always_ff @(posedge ck or negedge rst_n) if (!rst_n) g6_q[g] <= 8'(g * 7); else if (i1.p[0]) g6_q[g] <= (en ? b : w4) + t; end
  else begin : o always_ff @(posedge ck) g6_q[g] <= (en ? b : w4) ^ t; end
  assign t = g6_q[g] >> 1; end
wire [7:0] h7_q0, h7_q1; H7 #(1) h70(.ck(ck), .rn(rst_n), .d((w4 & g6_q[2])), .q(h7_q0)); H7 #(1) h71(.ck(ck), .rn(rst_n), .d((g6_q[2] & i1.q)), .q(h7_q1));

logic [7:0] q8; always_ff @(posedge h70.st[0]) q8 <= (b[0] ? w5 : w4);
assign o = {g6_q[2], w4, g6_q[3], h70.st, h7_q1, w5, i1_y, g6_q[1], h71.sm.x, g6_q[0], q8, i1.q, h70.mem[2], g6[3].t}; assign p = {1'b0, i1.p[0], h71.hold};
endmodule

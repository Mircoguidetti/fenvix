//C clk=4@0 rst_n
module H2 #(parameter int S = 1)(input ck, input rn, input [7:0] d, output [7:0] q);
  logic [7:0] st = 5; logic [7:0] mem [0:3]; logic hold; logic [7:0] cfg;
  always_ff @(posedge ck) if (!rn) st <= S; else begin st <= st + d; mem[st[1:0]] = d; end
  assign hold = d[2] & rn;
  if (S > 1) begin : bg logic [7:0] x; always_comb x = st ^ mem[1]; assign q = x + {7'd0, hold}; end
  else begin : sm wire [7:0] x = ~st; assign q = x; end
endmodule
interface I7 #(parameter K = 1)(input logic ck, input logic rn);
  logic v; logic [7:0] d, q; logic [7:0] m [0:3]; logic [1:0] p;
  modport s(input v, d, ck, rn, output q, inout p, m); modport t(input q, p, output v, d);
  task automatic push(input logic [7:0] x); m[p] <= x; p <= p + K[1:0]; endtask
  function automatic logic [7:0] look(input logic [1:0] y); look = m[y] ^ {6'd0, p}; endfunction
endinterface
module I7_s(I7.s z, input logic e, output logic [7:0] y);
  always_ff @(negedge z.ck or negedge z.rn) if (!z.rn) begin z.q <= 8'd135; z.p <= 0; for (int j = 0; j < 4; j++) z.m[j] <= 8'd3; end
    else begin if (z.v & e) begin z.m[z.p] <= z.d; z.p <= z.p + 1; end z.q <= z.d + z.q; end
  assign y = z.m[z.d[1:0]];
endmodule
module case_414520841(input clk, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [111:0] o, output [2:0] p);
logic [7:0] f1_n, f1_h, f1_o; logic [7:0] f1_v [0:3];
function static logic [7:0] f1_add(input logic [7:0] x, output logic [7:0] was); was = f1_n; f1_n = f1_n + x; return f1_n ^ was; endfunction
task static f1_put(input logic [1:0] i, input logic [7:0] x, inout logic [7:0] z); f1_v[i] <= x; if (x[0]) f1_v[i ^ 2'd1] <= z; z = z + x; endtask
always @(posedge clk) begin : f1_b logic [7:0] w, t; w = (b ^ b); t = f1_add((a - b), w); if (en) f1_put(2'(t), t, w); f1_o <= w + t; if (en) void'(f1_add(1, w)); end
always_ff @(posedge clk) f1_h <= f1_o ^ f1_v[2];
wire [7:0] h2_q0, h2_q1; H2 #(2) h20(.ck(clk), .rn(rst_n), .d({f1_v[3][2:0], f1_o[7:4]}), .q(h2_q0)); H2 #(3) h21(.ck(clk), .rn(rst_n), .d(f1_v[3]), .q(h2_q1));
always_ff @(posedge h20.st[0]) if (!h21.hold) h20.cfg <= {h21.bg.x[3:0], h20.st[7:4]};
always_ff @(posedge h20.st[0]) if (en) h21.cfg <= h20.cfg + h21.st;
logic [3:0][1:0][3:0] t3; wire [1:0] j4 = {f1_h[0:0], h2_q0[7:4]};
always_latch if (en) if (j4 < 2 && f) t3[0][j4] = 4'((a ^ h20.mem[1]));
always_latch if ((en & a[5])) if (j4 < 2 && f) t3[1][j4[0]] = 4'(f1_o);
always_latch if (f1_v[3][6]) if (j4 < 2 && f) t3[2][j4][1:0] = 4'(f1_v[3]);
always_latch if (h20.mem[1][6]) if (j4 < 2 && f) t3[3][j4][1:0] = 4'(f1_n);
wire [7:0] w5 = {t3[1][0], t3[0][0]};
wire [7:0] w6 = {4'd0, t3[1][h2_q0[1]]};
wire [7:0] i7_y; I7 #(2) i7(.ck(clk), .rn(rst_n)); I7_s i7_m(.z(i7), .e(!en), .y(i7_y));
assign i7.v = f; assign i7.d = {f1_o[3:0], w6[7:4]};
logic [7:0] q8 = 8'd30; always_ff @(negedge h20.st[0]) if (h20.st[0]) q8 <= (h21.bg.x | 8'd130);
assign o = {h2_q1, f1_v[3], i7.q, h20.mem[1], f1_o, f1_n, f1_h, h21.bg.x, h2_q0, h20.st, q8, i7_y, w6, w5}; assign p = {1'b0, h21.hold, i7.p[0]};
endmodule

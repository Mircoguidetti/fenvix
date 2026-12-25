//--- pmux
module t(input clk, input rst_n, input [7:0] d, input we, input [1:0] ad, output reg [31:0] q, output reg irq);
 reg [31:0] r; reg [31:0] rd; always @(posedge clk or negedge rst_n) if (!rst_n) r <= 32'hdead_beef; else if (we) r[ad*8 +: 8] <= d;
 always @* begin rd = 0; rd[7:0] = r[ad*8 +: 8]; if (ad == 2) rd[31:16] = r[31:16]; end
 always @(posedge clk or negedge rst_n) if (!rst_n) {q,irq} <= 0; else begin q <= rd; irq <= &r[7:0] | ^rd; end endmodule
//--- iface
interface bus_if #(parameter W=8)(input logic clk); logic v, r; logic [W-1:0] d; modport m(output v, d, input r); modport s(input v, d, output r); endinterface
module src(bus_if.m b, input [7:0] a, input go); always_ff @(posedge go) begin end assign b.v = go; assign b.d = a; endmodule
module snk(bus_if.s b, output logic [7:0] s); assign b.r = s[0] | ~s[3]; always_ff @(posedge b.clk) if (b.v && b.r) s <= s + b.d; endmodule
module t(input clk, input [7:0] a, input go, output [7:0] s, output r); bus_if #(8) i(clk); src x(i, a, go); snk y(i, s); assign r = i.r; endmodule
//--- ifarr
interface b_if; logic [7:0] d; logic v; endinterface
module w(b_if b, input [7:0] a); assign b.d = a + 1; assign b.v = a[0]; endmodule
module t(input clk, input [31:0] a, output logic [7:0] o, output logic [3:0] v); b_if b[4](); genvar g; generate for (g=0;g<4;g++) begin : G w u(b[g], a[8*g +: 8]); assign v[g] = b[g].v; end endgenerate
 always_ff @(posedge clk) o <= b[0].d ^ b[3].d; endmodule
//--- divclk
module t(input clk, input rst, input [3:0] a, output reg [3:0] q, p, output reg c2, c4);
 always @(posedge clk or posedge rst) if (rst) c2 <= 0; else c2 <= ~c2; always @(posedge c2 or posedge rst) if (rst) c4 <= 0; else c4 <= ~c4;
 always @(posedge c4) q <= q + a; always @(posedge clk) p <= q + c2; endmodule
//--- gate
module t(input clk, input en, input [3:0] a, output reg [3:0] q); reg l; always_latch if (!clk) l = en; wire g = clk & l; always_ff @(posedge g) q <= q + a; endmodule
//--- shreg
module t(input clk, input a, input [3:0] n, output reg [15:0] s, output o); always_ff @(posedge clk) s <= {s, a}; assign o = s[n]; endmodule
//--- lfsr
module t(input clk, input rst, input [7:0] d, output reg [31:0] crc); function automatic [31:0] nx(input [31:0] c, input [7:0] d); logic fb; nx = c; for (int i = 0; i < 8; i++) begin fb = nx[31] ^ d[7-i]; nx = nx << 1; if (fb) nx ^= 32'h04c11db7; end endfunction
 always_ff @(posedge clk) if (rst) crc <= '1; else crc <= nx(crc, d); endmodule
//--- prio
module t(input clk, input [7:0] r, output logic [2:0] g, output logic v, output logic [7:0] oh); always_comb begin g = '0; v = 0; for (int i = 7; i >= 0; i--) if (r[i]) begin g = i; v = 1; end oh = r & -r; end endmodule
//--- prio2
module t(input clk, input [7:0] r, output logic [2:0] g, output logic v); always_comb begin g = '0; v = 0; for (int i = 0; i < 8; i++) if (r[i]) begin g = i[2:0]; v = 1; break; end end endmodule
//--- fsm
typedef enum logic [2:0] {IDLE, RUN, WAIT_[2], DONE=7} s_t; module t(input clk, input rst, input go, input [3:0] n, output s_t s, output logic [3:0] c); s_t nx;
 always_ff @(posedge clk) if (rst) begin s <= IDLE; c <= 0; end else begin s <= nx; if (s == RUN) c <= c + 1; else if (nx inside {IDLE, DONE}) c <= 0; end
 always_comb begin nx = s; unique case (s) IDLE: if (go) nx = RUN; RUN: if (c == n) nx = WAIT_0; WAIT_0: nx = WAIT_1; WAIT_1: nx = DONE; DONE: nx = IDLE; default: nx = IDLE; endcase end endmodule
//--- signmac
module t(input clk, input signed [7:0] a, b, input clr, output reg signed [19:0] acc, output signed [7:0] sat); wire signed [15:0] p = a * b; always @(posedge clk) acc <= clr ? p : acc + p;
 assign sat = acc > 127 ? 8'sd127 : acc < -128 ? -8'sd128 : acc[7:0]; endmodule
//--- rnd
module t(input clk, input signed [11:0] x, output signed [7:0] y, output [7:0] z); assign y = (x + 12'sd8) >>> 4; assign z = (x[11:0] + 8) / 16; endmodule
//--- bram
module t(input clk, input [3:0] a, b, input [15:0] d, input [1:0] be, output reg [15:0] q, r); reg [15:0] m [0:15]; integer i; initial for (i=0;i<16;i=i+1) m[i] = i*3;
 always @(posedge clk) begin for (i=0;i<2;i=i+1) if (be[i]) m[a][8*i +: 8] <= d[8*i +: 8]; q <= m[a]; end always @(posedge clk) r <= m[b]; endmodule
//--- bram2
module t(input clk, input ck2, input [3:0] a, b, input [7:0] d, e, input wa, wb, output reg [7:0] q, r); reg [7:0] m [0:15];
 always @(posedge clk) begin if (wa) m[a] <= d; q <= m[a]; end always @(posedge ck2) begin if (wb) m[b] <= e; r <= m[b]; end endmodule
//--- afifo
module t(input wclk, rclk, input wr, rd, input [7:0] d, output [7:0] q, output full, empty); reg [7:0] m [0:7]; reg [3:0] wp=0, rp=0, wg=0, rg=0, wg1=0, wg2=0, rg1=0, rg2=0;
 wire [3:0] wn = wp + (wr & ~full), rn = rp + (rd & ~empty); always @(posedge wclk) begin if (wr & ~full) m[wp[2:0]] <= d; wp <= wn; wg <= wn ^ (wn >> 1); {rg2, rg1} <= {rg1, rg}; end
 always @(posedge rclk) begin rp <= rn; rg <= rn ^ (rn >> 1); {wg2, wg1} <= {wg1, wg}; end assign empty = rg == wg2; assign full = wg == {~rg2[3:2], rg2[1:0]}; assign q = m[rp[2:0]]; endmodule
//--- tribus
module t(input clk, input [1:0] s, input [7:0] a, b, output [7:0] y); wire [7:0] bus; assign bus = s == 1 ? a : 8'hzz; assign bus = s == 2 ? b : 8'hzz; assign bus = (s == 0 | s == 3) ? 8'h55 : 8'hzz; assign y = bus + 1; endmodule
//--- tribus2
module d(input e, input [7:0] a, inout [7:0] b); assign b = e ? a : 'z; endmodule module t(input clk, input [1:0] s, input [7:0] a, b, output reg [7:0] y); wire [7:0] bus; d x(s==1, a, bus); d z(s!=1, b, bus); always @(posedge clk) y <= bus; endmodule
//--- pstruct
package P; typedef struct packed { logic v; logic [3:0] op; union packed { logic [7:0] imm; struct packed { logic [3:0] a, b; } r; } u; } ins_t; function automatic ins_t dec(input logic [12:0] x); dec = ins_t'(x); dec.v = ^x; endfunction endpackage
module t import P::*; (input clk, input [12:0] x, output ins_t o, output logic [7:0] y); ins_t [1:0] p; always_ff @(posedge clk) p <= {p[0], dec(x)}; assign o = p[1]; always_comb case (p[0]) inside {1'b1, 4'h?, 8'h0?}: y = p[0].u.r.b; {1'b?, 4'b1???, 8'h??}: y = p[0].u.imm; default: y = '1; endcase endmodule

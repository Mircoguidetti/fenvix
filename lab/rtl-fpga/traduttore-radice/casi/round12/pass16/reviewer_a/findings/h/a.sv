typedef enum logic [1:0] {IDLE, RUN, DONE, ERR} st_t;
module sub1(input a, output y); assign y = ~a; endmodule
module bufz(input a, en, output y); assign y = en ? a : 1'bz; endmodule
module t_str(input clk, input [23:0] s, output reg o); always @(posedge clk) o <= s == "xyz"; endmodule
module t_strp(input clk, input a, output reg o); parameter MODE = "max"; generate if (MODE == "max") always @(posedge clk) o <= a; else always @(posedge clk) o <= ~a; endgenerate endmodule
module t_two(input clk, input a, b, output w); sub1 u1(.a(a), .y(w)); sub1 u2(.a(b), .y(w)); endmodule
module t_twogen(input clk, input a, b, output w); generate if (1) begin : g assign w = a; assign w = b; end endgenerate endmodule
module t_twobit(input clk, input a, b, output [1:0] w); assign w[0] = a; assign w[0] = b; assign w[1] = a; endmodule
module t_twoconc(input clk, input a, b, output w, v); assign {w, v} = {a, b}; assign w = b; endmodule
module t_bus(input clk, input a, b, ea, eb, output o); wire w; bufz u1(a, ea, w); bufz u2(b, eb, w); assign o = w; endmodule
module t_caseeq(input clk, input [3:0] s, output reg [1:0] o); always @(posedge clk) case (s) 4'b1zzz: o <= 1; 4'bz1zz: o <= 2; default: o <= 0; endcase endmodule
module t_casex2(input clk, input [3:0] s, output reg [1:0] o); always @(posedge clk) case (s) 4'b1xxx: o <= 1; default: o <= 0; endcase endmodule
module t_casezx(input clk, input [3:0] s, output reg [1:0] o); always @(posedge clk) casez (s) 4'b1xx?: o <= 1; 4'b01??: o <= 2; default: o <= 0; endcase endmodule
module t_neqx(input clk, input [3:0] s, output reg o); always @(posedge clk) o <= (s !== 4'bxxxx); endmodule
module t_isunk(input clk, input [3:0] s, output reg o); always @(posedge clk) o <= $isunknown(s) | (^s === 1'bx); endmodule
module t_xorx(input clk, input [3:0] s, output reg o); always @(posedge clk) if (^s === 1'bx) o <= 1; else o <= 0; endmodule
module t_nbacomb(input clk, input a, en, output reg o); reg q; always @* if (!clk) q <= en; wire g = clk & q; always @(posedge g) o <= a; endmodule
module t_nbacomb2(input clk, input a, b, output reg o, output reg p); reg q; always @(*) q <= a & b; always @(posedge clk) o <= q; always @(*) p <= q ^ a; endmodule
module t_nbamix(input clk, input a, b, output reg o, output reg p); always @(*) begin o <= a; p = o ^ b; end endmodule
module t_nbasel(input clk, input [3:0] a, input [1:0] s, output reg [3:0] o, output reg p); always @(*) begin o <= 0; o[s] <= 1; p <= o[a[1:0]]; end endmodule
module t_nbacase(input clk, input rst, a, output reg [1:0] st); reg [1:0] nx; always @(*) begin nx <= st; case (st) 0: if (a) nx <= 1; 1: nx <= 2; default: nx <= 0; endcase end always @(posedge clk) if (rst) st <= 0; else st <= nx; endmodule
module t_clkderiv(input clk, input d, output reg o); reg c2; always @(posedge clk) c2 <= ~c2; wire c3 = c2; reg q; always @(posedge clk) q <= d; always @(posedge c3) o <= q; endmodule
module t_enumn(input clk, input rst, a, output logic [1:0] o); st_t s, n; always_comb begin n = s; unique case (s) IDLE: if (a) n = RUN; RUN: n = DONE; DONE: n = IDLE; endcase end always_ff @(posedge clk or negedge rst) if (!rst) s <= IDLE; else s <= n; assign o = s; endmodule
module t_upd(input clk, input [7:0] d, input [2:0] i, output logic [7:0] o); logic [7:0] m [8]; always_ff @(posedge clk) begin m[i] <= d; m[i+3'd1] <= d+1; end assign o = m[d[2:0]]; endmodule
module t_loopio(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] sh [4]; always_ff @(posedge clk) begin for (int i = 3; i > 0; i--) sh[i] <= sh[i-1]; sh[0] <= d; end assign o = sh[3]; endmodule
module t_loopup(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] sh [4]; always_ff @(posedge clk) begin for (int i = 0; i < 3; i++) sh[i+1] <= sh[i]; sh[0] <= d; end assign o = sh[3]; endmodule
module t_ringp(input clk, input rst, push, pop, input [7:0] d, output logic [7:0] o); logic [7:0] m [5]; logic [2:0] w, r; always_ff @(posedge clk) if (rst) begin w <= 0; r <= 0; end else begin if (push) begin m[w] <= d; w <= w == 4 ? 0 : w + 1; end if (pop) r <= r == 4 ? 0 : r + 1; end assign o = m[r]; endmodule
module t_past1(input clk, input [2:0] i, input [7:0] d, output logic [7:0] o); logic [7:0] m [6]; always_ff @(posedge clk) if (i < 6) m[i] <= d; assign o = m[i]; endmodule
module t_sgn(input clk, input signed [7:0] a, input [7:0] b, output logic signed [15:0] o); always_ff @(posedge clk) o <= a * b + (a >>> 2) + $signed(b); endmodule
module t_fnsub(input clk, input [7:0] a, output logic [7:0] o); function [7:0] f(input [7:0] x); integer i; begin f = 0; for (i = 0; i < 8; i = i + 1) f[7-i] = x[i]; end endfunction always @(posedge clk) o <= f(a) ^ f(o); endmodule
module t_sooner1(input clk, input [7:0] a, output reg [7:0] o); reg c; integer i; always @* begin c = 0; for (i = 0; i < 8; i = i + 1) begin o[i] = a[i] ^ c; c = a[i] & c | a[i]; end end endmodule
module t_sooner2(input clk, input [7:0] a, input s, output reg [7:0] o); reg [7:0] t; always @* begin if (s) begin t = a + 1; o = t; end else begin o = a; t = 0; end end endmodule

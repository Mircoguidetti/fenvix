package cfg_pkg;
 typedef enum logic [2:0] {ADD = 3'd0, SUB = 3'd1, SLL = 3'd2, SRA = 3'd3, SLT = 3'd4, XORR = 3'd5} op_e;
 typedef struct packed { logic valid; logic [3:0] id; logic [31:0] data; } pkt_t;
 localparam int unsigned DEPTH = 8; localparam int AW = $clog2(DEPTH);
 function automatic logic [31:0] bswap(input logic [31:0] x); return {x[7:0], x[15:8], x[23:16], x[31:24]}; endfunction
endpackage
module dff_ar #(parameter RESET = 0, parameter W = 1)(input clk, rst_n, input [W-1:0] d, output reg [W-1:0] q);
 always @(posedge clk or negedge rst_n) if (!rst_n) q <= RESET; else q <= d;
endmodule
module sync_fifo #(parameter WIDTH = 8, parameter DEPTH = 16)(input clk, rst_n, push, pop, input [WIDTH-1:0] din, output [WIDTH-1:0] dout, output full, empty, output [$clog2(DEPTH):0] level);
 localparam AW = $clog2(DEPTH); reg [WIDTH-1:0] mem [0:DEPTH-1]; reg [AW:0] wp, rp;
 assign empty = wp == rp; assign full = wp[AW] != rp[AW] && wp[AW-1:0] == rp[AW-1:0]; assign level = wp - rp; assign dout = mem[rp[AW-1:0]];
 always @(posedge clk or negedge rst_n) if (!rst_n) begin wp <= 0; rp <= 0; end else begin if (push && !full) wp <= wp + 1'b1; if (pop && !empty) rp <= rp + 1'b1; end
 always @(posedge clk) if (push && !full) mem[wp[AW-1:0]] <= din;
endmodule
module alu import cfg_pkg::*; (input op_e op, input [31:0] a, b, output logic [31:0] r, output logic z);
 wire signed [31:0] sa = a; wire [4:0] sh = b[4:0];
 always_comb begin unique case (op) ADD: r = a + b; SUB: r = a - b; SLL: r = a << sh; SRA: r = sa >>> sh; SLT: r = {31'b0, $signed(a) < $signed(b)}; default: r = a ^ b; endcase end
 assign z = ~|r;
endmodule
module uart_tx #(parameter CLK_HZ = 1_000_000, parameter BAUD = 115200)(input clk, rst_n, start, input [7:0] data, output reg tx, output busy);
 localparam DIV = CLK_HZ / BAUD; localparam CW = $clog2(DIV + 1); reg [CW-1:0] cnt; reg [3:0] idx; reg [9:0] sh;
 assign busy = idx != 0;
 always @(posedge clk or negedge rst_n) if (!rst_n) begin cnt <= 0; idx <= 0; sh <= 10'h3ff; tx <= 1; end
  else if (!busy) begin tx <= 1; if (start) begin sh <= {1'b1, data, 1'b0}; idx <= 10; cnt <= 0; end end
  else if (cnt == DIV - 1) begin cnt <= 0; tx <= sh[0]; sh <= {1'b1, sh[9:1]}; idx <= idx - 1; end else cnt <= cnt + 1;
endmodule
module fir #(parameter N = 4, parameter W = 8)(input clk, input signed [W-1:0] x, output logic signed [2*W+1:0] y);
 localparam logic signed [W-1:0] C [N] = '{8'sd3, -8'sd5, 8'sd7, -8'sd1}; logic signed [W-1:0] d [N]; logic signed [2*W+1:0] acc;
 always_ff @(posedge clk) begin d[0] <= x; for (int i = 1; i < N; i++) d[i] <= d[i-1]; y <= acc; end
 always_comb begin acc = '0; for (int i = 0; i < N; i++) acc += d[i] * C[i]; end
endmodule
module arb #(parameter N = 4)(input clk, rst_n, input [N-1:0] req, output logic [N-1:0] gnt);
 logic [N-1:0] mask; logic [2*N-1:0] dbl; assign dbl = {req, req & mask};
 always_comb begin gnt = '0; for (int i = 0; i < 2*N; i++) if (dbl[i] && gnt == '0) gnt[i % N] = 1'b1; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) mask <= '1; else if (|gnt) mask <= ~((gnt - 1'b1) | gnt);
endmodule
module crc32(input clk, rst_n, en, input [7:0] d, output reg [31:0] c);
 function [31:0] nxt(input [31:0] cc, input [7:0] dd); integer k; reg [31:0] t; begin t = cc ^ dd; for (k = 0; k < 8; k = k + 1) t = t[0] ? (t >> 1) ^ 32'hEDB88320 : t >> 1; nxt = t; end endfunction
 always @(posedge clk or negedge rst_n) if (!rst_n) c <= 32'hffffffff; else if (en) c <= nxt(c, d);
endmodule
module regs #(parameter AW = 4)(input clk, rst_n, we, input [AW-1:0] addr, input [3:0] be, input [31:0] wd, output logic [31:0] rd, output [7:0] ctl);
 logic [31:0] r [0:3]; assign ctl = r[0][7:0];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < 4; i++) r[i] <= '0; else if (we) for (int b = 0; b < 4; b++) if (be[b]) r[addr[3:2]][8*b +: 8] <= wd[8*b +: 8];
 always_comb case (addr[3:2]) 2'd0: rd = r[0]; 2'd1: rd = r[1]; 2'd2: rd = r[2]; 2'd3: rd = r[3]; endcase
endmodule
module pwm #(parameter W = 8)(input clk, rst_n, input [W-1:0] duty, output pwm); reg [W-1:0] c; always @(posedge clk or negedge rst_n) if (!rst_n) c <= 0; else c <= c + 1; assign pwm = c < duty; endmodule
module div_seq(input clk, rst_n, st, input [15:0] n, d, output reg [15:0] q, output reg [15:0] r, output reg done);
 reg [4:0] k; reg [31:0] w; wire [16:0] t = w[31:15] - {1'b0, d};
 always @(posedge clk or negedge rst_n) if (!rst_n) begin k <= 0; done <= 0; w <= 0; q <= 0; r <= 0; end else begin done <= 0; if (st) begin w <= {16'b0, n}; k <= 16; end else if (k != 0) begin w <= t[16] ? {w[30:0], 1'b0} : {t[15:0], w[14:0], 1'b1}; k <= k - 1; if (k == 1) done <= 1; end else begin q <= w[15:0]; r <= w[31:16]; end end
endmodule
module cg(input clk, en, output g); reg l; always_latch if (!clk) l = en; assign g = clk & l; endmodule
module gray #(parameter W = 4)(input clk, rst_n, inc, output reg [W-1:0] g); reg [W-1:0] b; wire [W-1:0] bn = b + inc; always @(posedge clk or negedge rst_n) if (!rst_n) {b, g} <= 0; else {b, g} <= {bn, (bn >> 1) ^ bn}; endmodule
module bar #(parameter W = 32, parameter S = $clog2(W))(input [W-1:0] a, input [S-1:0] s, output [W-1:0] y); wire [W-1:0] st [S:0]; assign st[0] = a; genvar g; generate for (g = 0; g < S; g = g + 1) begin : l assign st[g+1] = s[g] ? {st[g][W-1-(1<<g):0], st[g][W-1 -: (1<<g)]} : st[g]; end endgenerate assign y = st[S]; endmodule
module top import cfg_pkg::*; (input clk, input rst_n, input [31:0] a, b, input [7:0] c, input op_e op, output [31:0] o [0:9], output [15:0] m);
 pkt_t p; always_ff @(posedge clk) if (c[0]) p <= '{valid: 1'b1, id: a[3:0], data: bswap(b)}; assign o[0] = p.valid ? p.data ^ 32'(p.id) : '0;
 dff_ar #(.RESET(1'b0)) f0(clk, rst_n, a[0], m[0]); dff_ar #(.RESET(0)) f1(clk, rst_n, a[1], m[1]); dff_ar #(.RESET(1), .W(1)) f2(clk, rst_n, a[2], m[2]); dff_ar #(.RESET(1'b1)) f3(clk, rst_n, a[3], m[3]); dff_ar #(.RESET(8'hff), .W(8)) f4(clk, rst_n, a[7:0], o[1][7:0]); dff_ar #(.RESET(255), .W(8)) f5(clk, rst_n, a[7:0], o[1][15:8]);
 sync_fifo #(.WIDTH(8), .DEPTH(DEPTH)) q0(clk, rst_n, c[1], c[2], a[7:0], o[1][23:16], m[4], m[5], o[1][27:24]); assign o[1][31:28] = 0;
 sync_fifo #(16, 4) q1(clk, rst_n, c[1], c[3], a[15:0], o[2][15:0], m[6], m[7], o[2][18:16]); assign o[2][31:19] = '0;
 alu u(op, a, b, o[3], m[8]); uart_tx t(clk, rst_n, c[4], a[7:0], m[9], m[10]); wire signed [17:0] y; fir fi(clk, a[7:0], y); assign o[4] = 32'(y);
 arb ar(clk, rst_n, c[3:0], o[5][3:0]); assign o[5][31:4] = 0; crc32 cr(clk, rst_n, c[5], a[7:0], o[6]); regs rg(clk, rst_n, c[6], a[3:0], b[3:0], b, o[7], o[8][7:0]);
 pwm pw(clk, rst_n, c, m[11]); div_seq ds(clk, rst_n, c[7], a[15:0], b[15:0], o[8][23:8], , m[12]); wire gc; cg g(clk, c[0], gc); reg [3:0] gq; always_ff @(posedge gc or negedge rst_n) if (!rst_n) gq <= 0; else gq <= gq + 1'b1; assign o[8][31:28] = gq; gray gr(clk, rst_n, c[2], o[8][27:24]);
 bar br(a, b[4:0], o[9]); assign m[15:13] = 0;
endmodule

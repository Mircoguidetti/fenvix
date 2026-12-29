// FSM one-hot w/ enum index, reverse case, timers; watchdogs; macros
`define FF(q, d, clk, rst, val) always_ff @(posedge clk or negedge rst) if (!rst) q <= val; else q <= d;
`define FFL(q, d, en, clk, rst, val) always_ff @(posedge clk or negedge rst) begin if (!(rst)) begin q <= (val); end else begin if (en) begin q <= (d); end end end
module k8(input logic clk_i, rst_ni, input logic go, ack, err, input logic [7:0] lim, output logic req, busy, to, output logic [7:0] st_o, output logic [2:0] idx);
  typedef enum int unsigned { IDLE_B = 0, REQ_B, WAIT_B, DATA_B, ERR_B } b_e;
  typedef enum logic [4:0] { IDLE = 5'b1 << IDLE_B, REQ = 5'b1 << REQ_B, WAITS = 5'b1 << WAIT_B, DATA = 5'b1 << DATA_B, ERR = 5'b1 << ERR_B } s_e;
  s_e s_q, s_d; logic [7:0] t_q, t_d; logic [2:0] n_q;
  always_comb begin s_d = s_q; t_d = '0; req = 0; to = 0;
    unique case (1'b1) s_q[IDLE_B]: if (go) s_d = REQ; s_q[REQ_B]: begin req = 1; s_d = WAITS; end
      s_q[WAIT_B]: begin t_d = t_q + 1; if (ack) s_d = DATA; else if (t_q >= lim) begin s_d = ERR; to = 1; end end
      s_q[DATA_B]: if (n_q == 5) s_d = IDLE; else if (err) s_d = ERR; s_q[ERR_B]: if (!err) s_d = IDLE; default: s_d = IDLE; endcase end
  `FF(s_q, s_d, clk_i, rst_ni, IDLE) `FF(t_q, t_d, clk_i, rst_ni, '0) `FFL(n_q, s_q[DATA_B] ? n_q + 1 : '0, s_q[DATA_B] | go, clk_i, rst_ni, '0)
  assign busy = !(s_q inside {IDLE, ERR}); assign st_o = {3'(n_q), s_q}; always_comb begin idx = '0; for (int i = 0; i < 5; i++) if (s_q[i]) idx = 3'(i); end
endmodule
// saturating accumulators bank with write-back forwarding, sign ext modes, sel of struct arrays through ports
package kp; typedef struct packed { logic [1:0] mode; logic signed [11:0] v; logic en; } op_t; typedef struct { logic [3:0] a; op_t o; } uop_t; endpackage
module k9 import kp::*; (input logic clk, rst, input op_t [3:0] ops, input logic [3:0][2:0] ad, output logic signed [15:0] r [8], output logic [7:0] ov);
  logic signed [15:0] b [8]; logic signed [16:0] s; logic signed [15:0] x;
  always_ff @(posedge clk) if (rst) begin b <= '{8{'0}}; ov <= '0; end else for (int i = 0; i < 4; i++) if (ops[i].en) begin
      unique case (ops[i].mode) 2'd0: x = ops[i].v; 2'd1: x = {4'b0, ops[i].v}; 2'd2: x = ops[i].v <<< 4; 2'd3: x = ops[i].v[7:0]; endcase
      s = b[ad[i]] + x; if (s[16] != s[15]) begin ov[ad[i]] <= 1; b[ad[i]] <= {s[16], {15{~s[16]}}}; end else b[ad[i]] <= s[15:0]; end
  assign r = b;
endmodule
module k10 #(parameter int L=3, parameter int unsigned CFG [L] = '{3,5,8}, parameter string NAME="ai", parameter real F = 1.5, parameter logic [L-1:0][7:0] T = {8'd9,8'd7,8'd5})(input logic clk, input logic [L-1:0][15:0] x, output logic [L-1:0][15:0] y, output logic [31:0] z);
  localparam int TOT = CFG[0] + CFG[1] + CFG[2]; localparam int SC = int'(F * 4); 
  for (genvar i = 0; i < L; i++) begin : g if (NAME == "ai" && CFG[i] > 4) begin : big logic [CFG[i]-1:0][15:0] sr; always_ff @(posedge clk) sr <= {sr[CFG[i]-2:0], x[i]}; assign y[i] = sr[CFG[i]-1] + T[i]; end else begin : sml always_ff @(posedge clk) y[i] <= x[i] * SC; end end
  assign z = TOT * x[0] + $bits(g[1].big.sr) + $size(x);
endmodule

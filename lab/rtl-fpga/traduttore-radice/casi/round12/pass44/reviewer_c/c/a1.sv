// weight-stationary systolic array with double-buffered weights, skew registers, saturation
package tpu_pkg;
  parameter int DW = 8, AW = 24;
  typedef logic signed [DW-1:0] data_t;
  typedef logic signed [AW-1:0] acc_t;
  typedef struct packed { logic valid; logic last; data_t d; } act_t;
  typedef enum logic [2:0] {S_IDLE, S_LOADW, S_SWAP, S_FEED, S_DRAIN, S_DONE} st_e;
  typedef struct packed { logic [3:0] shift; logic round; data_t zp; } quant_t;
  function automatic data_t requant(acc_t a, quant_t q);
    logic signed [AW:0] t;
    t = a;
    if (q.round && q.shift != 0) t = t + (25'sd1 <<< (q.shift - 1));
    t = t >>> q.shift;
    t = t + q.zp;
    if (t > 127) return 8'sd127;
    else if (t < -128) return -8'sd128;
    return t[DW-1:0];
  endfunction
endpackage
module pe import tpu_pkg::*; (input logic clk, rst_n, en, input logic wload, wswap, input data_t w_in, output data_t w_out,
   input act_t a_in, output act_t a_out, input acc_t s_in, output acc_t s_out);
  data_t w_shadow, w_act;
  logic signed [2*DW-1:0] prod;
  assign prod = a_in.d * w_act;
  assign w_out = w_shadow;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin w_shadow <= '0; w_act <= '0; a_out <= '0; s_out <= '0; end
    else begin
      if (wload) w_shadow <= w_in;
      if (wswap) w_act <= w_shadow;
      if (en) begin a_out <= a_in; s_out <= s_in + (a_in.valid ? acc_t'(prod) : '0); end
    end
endmodule
module skew #(parameter int N = 3, parameter type T = logic [7:0]) (input logic clk, rst_n, en, input T d, output T q);
  generate if (N == 0) begin : g0 assign q = d; end
  else begin : gn
    T sr [N];
    always_ff @(posedge clk or negedge rst_n)
      if (!rst_n) for (int i = 0; i < N; i++) sr[i] <= '0;
      else if (en) begin sr[0] <= d; for (int i = 1; i < N; i++) sr[i] <= sr[i-1]; end
    assign q = sr[N-1];
  end endgenerate
endmodule
module a1 import tpu_pkg::*; #(parameter int R = 4, C = 4) (input logic clk, rst_n, start, stall,
   input logic [7:0] len, input logic [R*DW-1:0] a_bus, input logic [C*DW-1:0] w_bus, input quant_t q,
   output logic [C*DW-1:0] y_bus, output logic [C-1:0] y_vld, output logic busy, done, output logic [15:0] perf_stall);
  st_e st, nx; logic [7:0] cnt;
  logic en; assign en = !stall;
  act_t a_w [R][C+1]; acc_t s_w [R+1][C]; data_t w_w [R+1][C];
  always_comb begin nx = st;
    unique case (st)
      S_IDLE: if (start) nx = S_LOADW;
      S_LOADW: if (cnt == R-1) nx = S_SWAP;
      S_SWAP: nx = S_FEED;
      S_FEED: if (en && cnt == len) nx = S_DRAIN;
      S_DRAIN: if (en && cnt == R+C) nx = S_DONE;
      S_DONE: nx = S_IDLE;
      default: nx = S_IDLE;
    endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= S_IDLE; cnt <= 0; perf_stall <= 0; end
    else begin st <= nx; if (nx != st) cnt <= 0; else if (st inside {S_LOADW} || en) cnt <= cnt + 1'b1;
      if (stall && st != S_IDLE && perf_stall != '1) perf_stall <= perf_stall + 1; end
  assign busy = st != S_IDLE; assign done = st == S_DONE;
  for (genvar r = 0; r < R; r++) begin : row
    act_t in;
    assign in = '{valid: st == S_FEED, last: cnt == len, d: a_bus[r*DW +: DW]};
    skew #(.N(r), .T(act_t)) u_sk (.clk, .rst_n, .en, .d(in), .q(a_w[r][0]));
    for (genvar c = 0; c < C; c++) begin : col
      pe u_pe (.clk, .rst_n, .en, .wload(st == S_LOADW), .wswap(st == S_SWAP), .w_in(w_w[r][c]), .w_out(w_w[r+1][c]),
        .a_in(a_w[r][c]), .a_out(a_w[r][c+1]), .s_in(s_w[r][c]), .s_out(s_w[r+1][c]));
    end
  end
  for (genvar c = 0; c < C; c++) begin : bot
    assign w_w[0][c] = w_bus[c*DW +: DW]; assign s_w[0][c] = '0;
    logic [C-1-c:0] v;
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) v <= '0; else if (en) v <= (C-c)'({v, a_w[R-1][c].valid});
    assign y_vld[c] = v[0];
    always_ff @(posedge clk) if (en) y_bus[c*DW +: DW] <= requant(s_w[R][c], q);
  end
endmodule
module a1_8 (input logic clk, rst_n, start, stall, input logic [7:0] len, input logic [63:0] a_bus, w_bus, input tpu_pkg::quant_t q, output logic [63:0] y_bus, output logic [7:0] y_vld, output logic busy, done, output logic [15:0] perf_stall);
 a1 #(8,8) u (.*); endmodule

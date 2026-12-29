// systolic array, TPU style, weight stationary
package tpu_pkg;
  parameter int DW = 8;
  parameter int AW = 32;
  typedef logic signed [DW-1:0] data_t;
  typedef logic signed [AW-1:0] acc_t;
  typedef struct packed { logic valid; logic load; data_t d; } north_t;
  typedef enum logic [2:0] {IDLE, LOADW, FEED, DRAIN, DONE} state_e;
  function automatic data_t sat8(input acc_t x, input logic [4:0] sh);
    acc_t r;
    r = (x + (sh == 0 ? 32'sd0 : (32'sd1 <<< (sh - 5'd1)))) >>> sh;
    if (r > 32'sd127) return 8'sd127;
    else if (r < -32'sd128) return -8'sd128;
    return data_t'(r);
  endfunction
endpackage

module pe import tpu_pkg::*; #(parameter bit REG_W = 1)(
  input  logic clk, rst_n, en,
  input  logic load,
  input  data_t a_i, output data_t a_o,
  input  data_t w_i, output data_t w_o,
  input  acc_t  s_i, output acc_t  s_o);
  data_t w_q;
  logic signed [2*DW-1:0] p;
  assign p = a_i * w_q;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin a_o <= '0; s_o <= '0; w_q <= '0; end
    else begin
      if (load) w_q <= w_i;
      if (en) begin a_o <= a_i; s_o <= s_i + acc_t'(p); end
    end
  assign w_o = w_q;
endmodule

module array import tpu_pkg::*; #(parameter int R = 4, C = 4)(
  input logic clk, rst_n, en, load,
  input  data_t [R-1:0] a, input data_t [C-1:0] w, output acc_t [C-1:0] s);
  data_t h [R-1:0][C:0];
  data_t v [R:0][C-1:0];
  acc_t  t [R:0][C-1:0];
  for (genvar r = 0; r < R; r++) begin : gr
    // skew
    if (r == 0) assign h[r][0] = a[r];
    else begin : sk
      data_t [r-1:0] d;
      always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) d <= '0; else if (en) d <= {d, a[r]};
      assign h[r][0] = d[r-1];
    end
    for (genvar c = 0; c < C; c++) begin : gc
      pe u_pe(.clk, .rst_n, .en, .load, .a_i(h[r][c]), .a_o(h[r][c+1]), .w_i(v[r][c]), .w_o(v[r+1][c]), .s_i(t[r][c]), .s_o(t[r+1][c]));
    end
  end
  for (genvar c = 0; c < C; c++) begin : gt
    assign v[0][c] = w[c];
    assign t[0][c] = '0;
    assign s[c] = t[R][c];
  end
endmodule

module a1 import tpu_pkg::*; #(parameter int N = 32)(
  input logic clk, rst_n, start,
  input logic [N*DW-1:0] din, input logic in_valid, output logic in_ready,
  input logic [4:0] shift, input logic [7:0] len,
  output logic [N*DW-1:0] dout, output logic out_valid, output logic done);
  state_e st, nx;
  logic [7:0] cnt; logic en;
  acc_t [N-1:0] s;
  always_comb begin
    nx = st; in_ready = 1'b0; en = 1'b0; done = 1'b0;
    unique case (st)
      IDLE: if (start) nx = LOADW;
      LOADW: begin in_ready = 1; if (in_valid && cnt == N-1) nx = FEED; end
      FEED: begin in_ready = 1; en = in_valid; if (in_valid && cnt == len) nx = DRAIN; end
      DRAIN: begin en = 1; if (cnt == 2*N) nx = DONE; end
      DONE: begin done = 1; nx = IDLE; end
      default: nx = IDLE;
    endcase
  end
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin st <= IDLE; cnt <= '0; end
    else begin
      st <= nx;
      if (st != nx) cnt <= '0;
      else if (en || (in_valid && in_ready)) cnt <= cnt + 8'd1;
    end
  array #(.R(N), .C(N)) u_arr(.clk, .rst_n, .en, .load(st == LOADW && in_valid), .a(st == FEED ? din : '0), .w(din), .s);
  logic [2*N-1:0] vp;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin vp <= '0; dout <= '0; end
    else begin
      if (en) vp <= {vp[2*N-2:0], st == FEED};
      for (int i = 0; i < N; i++) dout[i*DW +: DW] <= sat8(s[i], shift);
    end
  assign out_valid = vp[2*N-1];
endmodule

//C a01 clk=2
package npu_pkg;
  parameter int unsigned DW = 8, AW = 32;
  typedef enum logic [1:0] {IDLE, LOAD, RUN, DRAIN} st_e;
  typedef struct packed { logic valid; logic last; logic signed [DW-1:0] d; } beat_t;
  typedef struct packed { logic signed [AW-1:0] acc; logic ovf; } acc_t;
  function automatic logic signed [DW-1:0] sat8(input logic signed [AW-1:0] x, input logic [4:0] sh);
    logic signed [AW:0] r; logic signed [AW:0] y;
    r = sh == 0 ? '0 : (AW+1)'(1) <<< (sh - 1);
    y = (AW+1)'(x) + r;
    y = y >>> sh;
    if (y > 127) return 8'sd127; else if (y < -128) return -8'sd128; else return y[DW-1:0];
  endfunction
endpackage
module pe import npu_pkg::*; (input logic clk, rst_n, en, input beat_t a_i, input logic signed [DW-1:0] w_i, input logic wload, input acc_t p_i, output beat_t a_o, output logic signed [DW-1:0] w_o, output acc_t p_o);
  logic signed [DW-1:0] w_q; logic signed [2*DW-1:0] m; logic signed [AW:0] s;
  assign m = a_i.d * w_q; assign s = p_i.acc + m; assign w_o = w_q;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin w_q <= '0; a_o <= '0; p_o <= '0; end
    else begin
      if (wload) w_q <= w_i;
      if (en) begin a_o <= a_i; p_o.acc <= a_i.valid ? s[AW-1:0] : p_i.acc; p_o.ovf <= p_i.ovf | (a_i.valid & (s[AW] ^ s[AW-1])); end
    end
endmodule
module a01 import npu_pkg::*; #(parameter int R = 4, C = 4) (input logic clk, rst_n, en, wload, input beat_t [R-1:0] a, input logic signed [C-1:0][DW-1:0] w, input logic [4:0] sh, output logic signed [C-1:0][DW-1:0] q, output logic [C-1:0] ovf, output st_e st);
  beat_t ah [R][C+1]; logic signed [DW-1:0] wv [R+1][C]; acc_t pv [R+1][C];
  for (genvar i = 0; i < R; i++) begin : gr
    assign ah[i][0] = a[i];
    for (genvar j = 0; j < C; j++) begin : gc
      pe u (.clk, .rst_n, .en, .a_i(ah[i][j]), .w_i(wv[i][j]), .wload, .p_i(pv[i][j]), .a_o(ah[i][j+1]), .w_o(wv[i+1][j]), .p_o(pv[i+1][j]));
    end
  end
  for (genvar j = 0; j < C; j++) begin : gb
    assign wv[0][j] = w[j], pv[0][j] = '0;
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q[j] <= '0; ovf[j] <= 0; end else begin q[j] <= sat8(pv[R][j].acc, sh); ovf[j] <= pv[R][j].ovf; end
  end
  st_e n;
  always_comb begin n = st; unique case (st) IDLE: if (wload) n = LOAD; LOAD: if (!wload) n = RUN; RUN: if (a[0].last & a[0].valid) n = DRAIN; DRAIN: if (!ah[R-1][C].valid) n = IDLE; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) st <= IDLE; else st <= n;
endmodule

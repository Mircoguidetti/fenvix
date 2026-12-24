module t1(input clk, input rst_n, input vld, input [7:0] a, output logic [7:0] y, output logic [3:0] n);
  typedef enum logic [1:0] {IDLE, RUN, DONE} st_t; st_t st;
  function automatic logic ok(input st_t s, input logic v); return s == RUN && v; endfunction
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= IDLE; n <= 0; end else case (st) IDLE: if (vld) st <= RUN; RUN: begin n <= n + 1; if (&n) st <= DONE; end default: st <= IDLE; endcase
  always_ff @(posedge clk iff ok(st, vld)) y <= a;
endmodule

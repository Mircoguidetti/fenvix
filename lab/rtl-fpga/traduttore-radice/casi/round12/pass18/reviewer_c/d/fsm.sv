typedef enum logic [2:0] {IDLE, RUN, WAIT_[2], DONE=7} s_t; module t(input clk, input rst, input go, input [3:0] n, output s_t s, output logic [3:0] c); s_t nx;
 always_ff @(posedge clk) if (rst) begin s <= IDLE; c <= 0; end else begin s <= nx; if (s == RUN) c <= c + 1; else if (nx inside {IDLE, DONE}) c <= 0; end
 always_comb begin nx = s; unique case (s) IDLE: if (go) nx = RUN; RUN: if (c == n) nx = WAIT_0; WAIT_0: nx = WAIT_1; WAIT_1: nx = DONE; DONE: nx = IDLE; default: nx = IDLE; endcase end endmodule

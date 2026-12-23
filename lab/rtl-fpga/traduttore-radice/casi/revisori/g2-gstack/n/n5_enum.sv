module q(input logic clk, input logic rst_n, input logic go, output logic [1:0] o);
  typedef enum logic [1:0] {IDLE, RUN, FINE} st_t; st_t s_q, s_d;
  always_comb begin s_d = s_q; case (s_q) IDLE: if (go) s_d = RUN; RUN: s_d = FINE; default: s_d = IDLE; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) s_q <= IDLE; else s_q <= s_d;
  assign o = s_q;
endmodule

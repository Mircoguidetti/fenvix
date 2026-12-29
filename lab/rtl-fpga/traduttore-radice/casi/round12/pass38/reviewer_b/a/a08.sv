module a08(input clk, input rst, input s, input [7:0] n, input signed [15:0] x, output logic busy, output logic done, output logic signed [31:0] o, output logic [2:0] stq);
 typedef enum logic [2:0] {IDLE, LOAD, RUN[3], FLUSH = 3'd7} st_t; st_t st, nx; logic [7:0] c; logic signed [31:0] acc;
 always_comb begin nx = st; unique case (st) IDLE: if (s) nx = LOAD; LOAD: nx = RUN0; RUN0: nx = RUN1; RUN1: nx = RUN2; RUN2: nx = c == 0 ? FLUSH : RUN0; FLUSH: nx = st.first(); default: nx = IDLE; endcase end
 always_ff @(posedge clk) if (rst) begin st <= IDLE; c <= 0; acc <= 0; o <= 0; end else begin st <= nx; case (st) inside LOAD: begin c <= n; acc <= 0; end [RUN0:RUN2]: begin acc <= acc + (x * (st == RUN1 ? 3 : -1)); if (st == RUN2) c <= c - 1; end FLUSH: o <= acc / 7 + acc % 5; endcase end
 assign busy = st != IDLE, done = st == FLUSH, stq = st;
endmodule

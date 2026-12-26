module e1(input clk, input rst, input go, output busy);
 typedef enum {IDLE = 0, RUN = 1, DONE = 2} idx_t;
 logic [2:0] st, nx;
 always_comb begin nx = '0; case (1'b1) st[IDLE]: if (go) nx[RUN] = 1; else nx[IDLE] = 1; st[RUN]: nx[DONE] = 1; st[DONE]: nx[IDLE] = 1; default: ; endcase end
 always_ff @(posedge clk) if (rst) st <= 3'b001; else st <= nx;
 assign busy = st[RUN];
endmodule

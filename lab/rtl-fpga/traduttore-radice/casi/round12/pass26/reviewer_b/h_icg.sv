package p; typedef enum logic [1:0] {IDLE, RUN, HOLD=2'd3} st_e; typedef struct packed {logic v; logic [6:0] d;} pk_t; endpackage
module icg(input clk, input en, input te, output gclk); logic l; always_latch if (!clk) l = en | te; assign gclk = clk & l; endmodule
module top import p::*; (input clk, input rst_n, input en, input [7:0] a, output logic [7:0] q, output pk_t o, output st_e s);
  wire g; icg u(.clk, .en, .te(1'b0), .gclk(g));
  st_e n; always_comb begin n = s; unique case (s) IDLE: if (en) n = RUN; RUN: if (a[0]) n = HOLD; HOLD: n = IDLE; default: n = IDLE; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= IDLE; else s <= n;
  always_ff @(posedge g or negedge rst_n) if (!rst_n) q <= '0; else q <= q + a;
  always_ff @(posedge g) o <= '{v: s == RUN, d: a[6:0]};
endmodule

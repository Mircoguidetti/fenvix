package p; typedef struct packed { logic v; logic [7:0] d; } s_t; endpackage
module t import p::*; (input clk, en, v, input [7:0] d, output s_t o, output logic [15:0] c, output hit); s_t s; always_latch if (!clk && en) s = '{v: v, d: d}; always_ff @(posedge clk) begin o <= s; c <= c + s.d; end assign hit = c == 16'h1234; endmodule

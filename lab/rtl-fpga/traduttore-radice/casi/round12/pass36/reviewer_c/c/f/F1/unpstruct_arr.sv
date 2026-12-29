package p; typedef struct { logic [7:0] a; logic v; } s_t; endpackage
module t import p::*; (input logic clk, rst_n, input logic [7:0] a, input logic [1:0] w, r, input logic en, output logic [7:0] y); s_t m [4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) m <= '{default:'{default:'0}}; else if (en) begin m[w].a <= a; m[w].v <= 1; end assign y = m[r].v ? m[r].a : 0; endmodule

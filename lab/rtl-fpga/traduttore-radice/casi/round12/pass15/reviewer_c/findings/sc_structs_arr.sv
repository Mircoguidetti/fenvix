typedef struct packed {logic v; logic [7:0] x; logic [3:0] g;} e_t;
module t(input clk, input we, input [7:0] x, input [3:0] tg, input [$clog2(32)-1:0] w, output logic [7:0] y, output logic h);
 e_t m [32]; always_ff @(posedge clk) begin if (we) m[w] <= '{1'b1,x,tg}; for (int i=0;i<32;i++) if (m[i].v && m[i].g==tg && !we) m[i].v <= 0; end always_comb begin y=0;h=0; for (int i=0;i<32;i++) if (m[i].v && m[i].g==tg) begin y = m[i].x; h=1; end end
endmodule

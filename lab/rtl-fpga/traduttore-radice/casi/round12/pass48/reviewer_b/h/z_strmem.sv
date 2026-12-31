module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 typedef struct packed {logic v; logic [2:0] t; logic [3:0] x;} s_t; s_t m[16]; always_ff @(posedge clk) begin if (we) m[a].x <= d[3:0]; if (en) m[b].t <= e[2:0]; if (!rst_n) for (int i=0;i<16;i++) m[i].v <= 0; q <= m[b]; end assign r = m[a].x;
endmodule

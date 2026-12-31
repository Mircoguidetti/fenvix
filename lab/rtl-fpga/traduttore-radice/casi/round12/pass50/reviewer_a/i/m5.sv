typedef struct packed {logic v; logic [2:0] dst;} rq_t;
module t(input clk, input rq_t [7:0][3:0] rq, input [2:0] p, input [2:0] d, output logic [7:0] g);
 always_comb begin g='0; for (int k=0;k<8;k++) begin logic [2:0] i; i = 3'(k) + p; for (int v=0;v<4;v++) begin if (!g[i] && rq[i][v].v && rq[i][v].dst==d) begin g[i]=1; break; end end if (g[0]) break; end end
endmodule

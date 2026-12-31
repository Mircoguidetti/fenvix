typedef struct packed {logic v; logic [2:0] dst;} rq_t;
module t(input clk, input rq_t [7:0][3:0] rq, input [2:0] p, output logic [7:0] g);
 always_comb begin g='0; for (int k=0;k<8;k++) begin automatic logic [2:0] i = 3'(k) + p; g[k] = rq[i][1].v; end end
endmodule

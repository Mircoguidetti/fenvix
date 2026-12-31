typedef struct packed {logic v; logic [2:0] dst;} rq_t;
module t(input clk, input rq_t [7:0][3:0] rq, input [2:0] p, output logic [7:0][3:0] g);
 always_comb begin g='0; for (int k=0;k<8;k++) for (int v=0;v<4;v++) if (rq[3'(k)+p][v].v && rq[3'(k)+p][v].dst==1) g[3'(k)+p][v]=1; end
endmodule

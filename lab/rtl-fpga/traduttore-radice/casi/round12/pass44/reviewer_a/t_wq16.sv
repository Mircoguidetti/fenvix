typedef struct packed {logic v; logic [3:0] op; logic [127:0] d; logic [15:0] m;} wq_t;
module wq(input clk, rst_n, input push, pop, input wq_t i, input [2:0] ha, input [15:0] hm, input [127:0] hd, output wq_t o, output logic f);
 wq_t [7:0] q; logic [3:0] w, r; assign o=q[r[2:0]]; assign f=(w-r)==8; always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin q<='0; w<=0; r<=0; end else begin if (push&&!f) begin q[w[2:0]]<=i; w<=w+1; end if (pop&&w!=r) begin q[r[2:0]].v<=0; r<=r+1; end
  for (int b=0;b<16;b++) if (hm[b]) begin q[ha].d[b*8+:8]<=hd[b*8+:8]; q[ha].m[b]<=1; end end endmodule

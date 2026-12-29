`define FF(q,d,r) always_ff @(posedge clk or negedge rst_n) begin if (!rst_n) q <= r; else q <= d; end
`define FFL(q,d,l,r) always_ff @(posedge clk or negedge rst_n) begin if (!rst_n) q <= r; else if (l) q <= d; end
// cache tag + plru + mshr
module e02 #(parameter WAYS=4,SETS=16,TW=10)(input clk, rst_n, input rv, input [TW+3:0] ra, input we, output logic hit, output logic [1:0] way, output logic miss, output logic dirty_ev, output logic [TW-1:0] ev_tag, input fill);
 typedef enum logic [1:0] {IDLE,LOOK,MISS,FILL} st_t; st_t st_q, st_d; logic [TW+3:0] a_q; logic we_q; logic [WAYS-1:0][TW-1:0] tg [SETS]; logic [SETS-1:0][WAYS-1:0] vld_q, dty_q; logic [SETS-1:0][2:0] pl_q; wire [3:0] ix=a_q[3:0]; wire [TW-1:0] t=a_q[TW+3:4]; logic [WAYS-1:0] hv; logic [1:0] vic;
 `FF(st_q,st_d,IDLE) `FFL(a_q,ra,rv&&st_q==IDLE,'0) `FFL(we_q,we,rv&&st_q==IDLE,1'b0)
 for (genvar w=0;w<WAYS;w++) assign hv[w]=vld_q[ix][w]&&tg[ix][w]==t;
 function automatic logic [1:0] enc(input logic [3:0] h); return {h[3]|h[2],h[3]|h[1]}; endfunction
 always_comb begin vic={pl_q[ix][0],pl_q[ix][0]?pl_q[ix][2]:pl_q[ix][1]}; priority casez (~vld_q[ix]) 4'b???1: vic=0; 4'b??10: vic=1; 4'b?100: vic=2; 4'b1000: vic=3; default:; endcase end
 always_comb begin st_d=st_q; hit=0; miss=0; dirty_ev=0; way=enc(hv); ev_tag=tg[ix][vic]; unique case (st_q) IDLE: if (rv) st_d=LOOK; LOOK: if (|hv) begin hit=1; st_d=IDLE; end else begin miss=1; dirty_ev=vld_q[ix][vic]&dty_q[ix][vic]; st_d=MISS; end MISS: if (fill) st_d=FILL; FILL: begin way=vic; st_d=IDLE; end endcase end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin vld_q<='0; dty_q<='0; pl_q<='0; end else begin if (st_q==FILL) begin vld_q[ix][vic]<=1'b1; dty_q[ix][vic]<=we_q; end else if (hit&&we_q) dty_q[ix][way]<=1'b1; if (hit||st_q==FILL) begin pl_q[ix][0]<=~way[1]; if (way[1]) pl_q[ix][2]<=~way[0]; else pl_q[ix][1]<=~way[0]; end end
 always_ff @(posedge clk) if (st_q==FILL) tg[ix][vic]<=t;
endmodule

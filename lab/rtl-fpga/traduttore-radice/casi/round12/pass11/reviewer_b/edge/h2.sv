// top=t
module t(input clk, rst_n, input [3:0] v, input [3:0][15:0] d, output logic [15:0] o, output logic ov, output logic [3:0] rdy, input ordy, output logic [31:0] st [2]);
 typedef struct packed {logic [1:0] src; logic [15:0] d;} f_t; f_t q [4]; logic [2:0] cnt; logic [1:0] rp, wp, last; logic [3:0] g;
 function automatic logic [3:0] rr(input logic [3:0] r, input logic [1:0] l); logic [7:0] dd; dd={r,r}; for (int k=1;k<=4;k++) if (r[(int'(l)+k)%4]) return 4'(1<<((int'(l)+k)%4)); return '0; endfunction
 assign g = cnt<4 ? rr(v,last) : '0; assign rdy=g; assign ov=cnt!=0; assign o=q[rp].d;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin cnt<=0; rp<=0; wp<=0; last<=3; st<='{default:0}; q<='{default:'0}; end else begin automatic logic push=|g, pop=ov&ordy; if (push) begin for (int i=0;i<4;i++) if (g[i]) begin q[wp]<='{src:2'(i),d:d[i]}; last<=2'(i); end wp<=wp+1; st[0]<=st[0]+1; end if (pop) begin rp<=rp+1; st[1]<=st[1]+q[rp].src; end cnt<=cnt+push-pop; end endmodule

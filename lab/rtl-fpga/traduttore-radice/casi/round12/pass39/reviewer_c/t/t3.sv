// issue queue 64 entries with 64x64 age matrix & 4 wakeups, select 2
module t3 #(parameter E=64)(input clk, rst, input iv, input [6:0] s0,s1, input [3:0] wv, input [3:0][6:0] wt, output logic [E-1:0] g, output logic fu, output logic [6:0] sel);
 logic [E-1:0] v,r0,r1,rq; logic [E-1:0][6:0] t0,t1; logic [E-1:0] age [E]; logic [E-1:0] al; assign al=~v&(v+1'b1); assign fu=&v;
 always_comb begin rq=v&r0&r1; for (int i=0;i<E;i++) g[i]=rq[i]&~|(rq&age[i]); sel='0; for (int i=0;i<E;i++) if (g[i]) sel|=t0[i]; end
 always_ff @(posedge clk) if (rst) begin v<='0; for (int i=0;i<E;i++) age[i]<='0; end else for (int i=0;i<E;i++) begin
  if (iv&al[i]) begin v[i]<=1; t0[i]<=s0; t1[i]<=s1; r0[i]<=0; r1[i]<=0; age[i]<=v; end else begin if (g[i]) v[i]<=0; for (int w=0;w<4;w++) if (wv[w]) begin if (wt[w]==t0[i]) r0[i]<=1; if (wt[w]==t1[i]) r1[i]<=1; end age[i]<=age[i]&~g; end end
endmodule

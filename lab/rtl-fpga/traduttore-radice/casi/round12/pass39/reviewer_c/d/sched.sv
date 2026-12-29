// scoreboard scheduler: age matrix, dependency bits, enum, unique0, wake-up; typedef arrays in ports
package sp; typedef enum logic [1:0] {FREE=0,WAIT=1,RDY=2,RUN=3} es; typedef struct packed {es s; logic [3:0] rd; logic [1:0][3:0] rs; logic [1:0] ok; logic [7:0] op;} ent; endpackage
module sched import sp::*; #(parameter E=6)(input clk, input rst_n, input iv, input [3:0] rd, input [1:0][3:0] rs, input [7:0] op, output full, input wv, input [3:0] wr, output logic isv, input isr, output logic [7:0] iop, output logic [3:0] ird, input flush);
 ent q [E]; logic [E-1:0][E-1:0] age; logic [15:0] busy; logic [E-1:0] fr, rq, gn, al;
 for (genvar i=0;i<E;i++) begin assign fr[i]=q[i].s==FREE; assign rq[i]=q[i].s==WAIT && &(q[i].ok | {q[i].rs[1]==wr & wv, q[i].rs[0]==wr & wv}); assign gn[i]=rq[i] & ~|(rq & age[i]); end
 assign full=~|fr; assign al=fr & -fr; assign isv=|rq;
 always_comb begin iop='x; ird='0; iop=0; unique0 case (1'b1) gn[0]: {ird,iop}={q[0].rd,q[0].op}; gn[1]: {ird,iop}={q[1].rd,q[1].op}; gn[2]: {ird,iop}={q[2].rd,q[2].op}; gn[3]: {ird,iop}={q[3].rd,q[3].op}; gn[4]: {ird,iop}={q[4].rd,q[4].op}; gn[5]: {ird,iop}={q[5].rd,q[5].op}; endcase end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin foreach (q[i]) q[i]<='0; age<='0; busy<='0; end else if (flush) begin foreach (q[i]) q[i].s<=FREE; busy<='0; end else begin
  if (wv) busy[wr]<=0;
  foreach (q[i]) begin for (int k=0;k<2;k++) if (wv && q[i].rs[k]==wr) q[i].ok[k]<=1;
   if (iv && !full && al[i]) begin q[i]<='{s:WAIT,rd:rd,rs:rs,ok:{~busy[rs[1]] | (wv&&wr==rs[1]), ~busy[rs[0]] | (wv&&wr==rs[0])},op:op}; age[i]<=~fr; for (int j=0;j<E;j++) if (j!=i) age[j][i]<=0; end
   if (gn[i] && isr) q[i].s<=FREE; end
  if (iv && !full) busy[rd]<=1; end
endmodule

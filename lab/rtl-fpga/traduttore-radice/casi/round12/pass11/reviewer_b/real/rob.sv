// top=core_be clocks=clk=2
package be_pkg; parameter int N=8; typedef logic [$clog2(N)-1:0] id_t; typedef struct packed {logic valid, done, exc; logic [4:0] rd; logic [31:0] res; logic [3:0] cause;} rob_t;
 typedef struct packed {logic v; id_t t1, t2; logic r1, r2; logic [31:0] v1, v2; logic [3:0] op; id_t dst;} rs_t; typedef union packed {logic [31:0] w; logic [3:0][7:0] b; struct packed {logic [6:0] f7; logic [4:0] rs2, rs1; logic [2:0] f3; logic [4:0] rd; logic [6:0] op;} r;} instr_t; endpackage
module core_be import be_pkg::*; (input logic clk, rst_n, input instr_t in, input logic iv, output logic irdy, output logic cv, output logic [4:0] crd, output logic [31:0] cres, output logic exc, input logic flush_ext);
 rob_t [N-1:0] rob; id_t hd, tl; logic [$clog2(N):0] cnt; rs_t rs[4]; logic [31:0] rf[32]; struct packed {logic v; id_t id;} [31:0] map;
 logic cdb_v; id_t cdb_id; logic [31:0] cdb_d; logic [3:0] rdy, sel; logic [1:0] si, fi; logic ff; logic flush;
 function automatic logic [31:0] alu(input [3:0] op, input [31:0] a, b); case (op) 0: alu=a+b; 1: alu=a<<b[4:0]; 2: alu=32'($signed(a)<$signed(b)); 3: alu=32'(a<b); 4: alu=a^b; 5: alu=a>>b[4:0]; 6: alu=a|b; 7: alu=a&b; 8: alu=a-b; 13: alu=$signed(a)>>>b[4:0]; default: alu='x; endcase endfunction
 always_comb begin ff=0; fi='0; for (int i=3;i>=0;i--) if (!rs[i].v) begin ff=1; fi=i[1:0]; end for (int i=0;i<4;i++) rdy[i]=rs[i].v&rs[i].r1&rs[i].r2; sel=rdy&-rdy; si={sel[3]|sel[2],sel[3]|sel[1]}; end
 assign irdy = cnt<N && ff; assign flush = flush_ext | (cv & exc);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin cdb_v<=0; cdb_id<=0; cdb_d<=0; end else begin cdb_v<=|rdy & ~flush; cdb_id<=rs[si].dst; cdb_d<=alu(rs[si].op, rs[si].v1, rs[si].v2); end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i=0;i<4;i++) rs[i]<='0; end else begin
   for (int i=0;i<4;i++) begin if (cdb_v && rs[i].v) begin if (!rs[i].r1 && rs[i].t1==cdb_id) begin rs[i].r1<=1; rs[i].v1<=cdb_d; end if (!rs[i].r2 && rs[i].t2==cdb_id) begin rs[i].r2<=1; rs[i].v2<=cdb_d; end end if (sel[i]) rs[i].v<=0; end
   if (iv && irdy) begin rs_t n; n='0; n.v=1; n.dst=tl; n.op={in.r.f7[5],in.r.f3}; n.t1=map[in.r.rs1].id; n.r1=!map[in.r.rs1].v || rob[n.t1].done; n.v1 = map[in.r.rs1].v ? rob[n.t1].res : rf[in.r.rs1];
     if (in.r.op[5]) begin n.t2=map[in.r.rs2].id; n.r2=!map[in.r.rs2].v || rob[n.t2].done; n.v2=map[in.r.rs2].v ? rob[n.t2].res : rf[in.r.rs2]; end else begin n.r2=1; n.v2={{20{in.w[31]}},in.w[31:20]}; end
     if (cdb_v && !n.r1 && n.t1==cdb_id) begin n.r1=1; n.v1=cdb_d; end if (cdb_v && !n.r2 && n.t2==cdb_id) begin n.r2=1; n.v2=cdb_d; end rs[fi]<=n; end
   if (flush) for (int i=0;i<4;i++) rs[i].v<=0; end
 assign cv = rob[hd].valid && rob[hd].done; assign crd=rob[hd].rd; assign cres=rob[hd].res; assign exc=rob[hd].exc;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rob<='0; hd<='0; tl<='0; cnt<='0; map<='0; end else begin
   if (cdb_v) begin rob[cdb_id].done<=1; rob[cdb_id].res<=cdb_d; end
   if (cv) begin rob[hd].valid<=0; hd<=hd+1; if (map[crd].v && map[crd].id==hd) map[crd].v<=0; end
   if (iv&&irdy) begin rob[tl]<='{valid:1,done:0,exc:in.r.op[1:0]!=3,rd:in.r.rd,res:'0,cause:4'd2}; tl<=tl+1; if (in.r.rd!=0) map[in.r.rd]<='{v:1,id:tl}; end
   cnt<=cnt+4'(iv&&irdy)-4'(cv);
   if (flush) begin for (int i=0;i<N;i++) rob[i].valid<=0; hd<='0; tl<='0; cnt<='0; for (int i=0;i<32;i++) map[i].v<=0; end end
 always_ff @(posedge clk) if (cv && !exc && crd!=0) rf[crd]<=cres;
endmodule

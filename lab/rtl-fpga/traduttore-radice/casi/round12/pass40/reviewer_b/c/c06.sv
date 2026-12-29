package ip; typedef enum logic [3:0] {NOP=0,MUL=1,MAC=2,MAX=3,MIN=4,ABS=5,SHL=6,SHR=7,CMP=8} op_e;
 typedef struct packed {op_e op; logic [2:0] rd; logic [2:0] rs1; logic [2:0] rs2;} r_t; typedef struct packed {op_e op; logic [2:0] rd; logic [5:0] imm;} i_t; typedef union packed {r_t r; i_t i; logic [12:0] raw;} ins_t; endpackage
module c06 import ip::*; (input clk, rst_n, input ins_t ins, input iv, output logic [31:0] res, output logic il);
 logic signed [7:0][3:0][7:0] rf; ins_t q; logic qv; logic signed [3:0][7:0] a,b,y; logic ill;
 function automatic void lane(input op_e op, input logic signed [7:0] x, z, w, output logic signed [7:0] o, output logic bad); bad=0; o=x;
  unique case (op) inside MUL: o=8'((16'(x)*16'(z))>>>4); MAC: begin logic signed [16:0] t; t = 17'(x)*17'(z)+17'(w)*17'sd16; t >>>= 4; o = t>127?8'sd127:t<-128?-8'sd128:t[7:0]; end [MAX:MIN]: o = (x>z)^(op==MIN)?x:z; ABS: o = x<0?-x:x; SHL: o=x<<<z[2:0]; SHR: o=x>>>z[2:0]; CMP: o={8{x<z}}; NOP:; default: bad=1; endcase endfunction
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin q<='0; qv<=0; end else begin q<=ins; qv<=iv; end
 always_comb begin a=rf[q.r.rs1]; b=q.raw[12]? {4{2'b0,q.i.imm}}:rf[q.r.rs2]; ill=0; for (int l=0;l<4;l++) begin logic bd; lane(q.r.op,a[l],b[l],rf[q.r.rd][l],y[l],bd); ill|=bd; end end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin for (int i=0;i<8;i++) rf[i]<={4{8'(i*17)}}; il<=0; end else begin il<=qv&ill; if (qv&&!ill&&q.r.op!=NOP) rf[q.r.rd]<=y; end
 assign res=rf[q.r.rd];
endmodule

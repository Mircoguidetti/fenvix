package rv; typedef enum logic [3:0] {ADD,SUB,SLL,SLT,SLTU,XOR_,SRL,SRA,OR_,AND_} alu_e;
typedef struct packed {logic [6:0] f7; logic [4:0] rs2, rs1; logic [2:0] f3; logic [4:0] rd; logic [6:0] op;} r_t; endpackage
module alu import rv::*; (input alu_e op, input [31:0] a, b, output logic [31:0] y);
 always_comb unique case (op) ADD: y=a+b; SUB: y=a-b; SLL: y=a<<b[4:0]; SLT: y=$signed(a)<$signed(b); SLTU: y=a<b; XOR_: y=a^b; SRL: y=a>>b[4:0]; SRA: y=$signed(a)>>>b[4:0]; OR_: y=a|b; AND_: y=a&b; default: y='x; endcase endmodule
module t import rv::*; (input clk, input rst_n, input [31:0] insn, input ivalid, input [31:0] drdata, output logic [31:0] daddr, dwdata, output logic [3:0] dbe, output logic dwe, output logic [31:0] pc, output logic trap);
 r_t r; assign r = insn; logic [31:0] x[1:31]; logic [31:0] a,b,imm,res,wb,npc; alu_e op; logic we, ill;
 assign a = (r.rs1==0) ? 0 : x[r.rs1]; assign b = r.rs2==0?0:x[r.rs2];
 always_comb unique case (r.op) 7'h23: imm = {{20{insn[31]}},insn[31:25],insn[11:7]}; 7'h63: imm={{19{insn[31]}},insn[31],insn[7],insn[30:25],insn[11:8],1'b0}; 7'h37,7'h17: imm={insn[31:12],12'b0}; 7'h6f: imm={{11{insn[31]}},insn[31],insn[19:12],insn[20],insn[30:21],1'b0}; default: imm={{20{insn[31]}},insn[31:20]}; endcase
 always_comb begin op=ADD; if (r.op inside {7'h33,7'h13}) case (r.f3) 0: op = (r.op==7'h33 && r.f7[5]) ? SUB : ADD; 1: op=SLL; 2: op=SLT; 3: op=SLTU; 4: op=XOR_; 5: op=r.f7[5]?SRA:SRL; 6: op=OR_; 7: op=AND_; endcase end
 alu u(.op, .a((r.op inside {7'h17,7'h6f}) ? pc : (r.op==7'h37 ? 32'd0 : a)), .b(r.op==7'h33 ?b:imm), .y(res));
 logic tk; always_comb begin tk=0; case (r.f3) 0: tk=a==b; 1: tk=a!=b; 4: tk=$signed(a)<$signed(b); 5: tk=$signed(a)>=$signed(b); 6: tk=a<b; 7: tk=a>=b; endcase end
 always_comb begin npc=pc+4; we=0; wb=res; ill=0; dwe=0; dbe=0; daddr=res; dwdata=b<<{res[1:0],3'b0};
  casez (r.op) 7'b0?10111,7'b0?10011: we=1; 7'h63: if (tk) npc=pc+imm; 7'h6f: begin we=1; wb=pc+4; npc=res; end 7'h67: begin we=1; wb=pc+4; npc=res&~32'd1; end
  7'h03: begin we=1; case (r.f3) 0: wb=32'(signed'(drdata[8*res[1:0]+:8])); 1: wb=32'(signed'(drdata[16*res[1]+:16])); 2: wb=drdata; 4: wb=drdata[8*res[1:0]+:8]; 5: wb=drdata[16*res[1]+:16]; default: ill=1; endcase end
  7'h23: begin dwe=1; case(r.f3) 0: dbe=1<<res[1:0]; 1: dbe=3<<res[1:0]; 2: dbe=15; default: ill=1; endcase end default: ill=1; endcase end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin pc<=32'h80000000; trap<=0; end else if (ivalid && !trap) begin if (ill) trap<=1; else begin pc<=npc; if (we && r.rd!=0) x[r.rd]<=wb; end end
endmodule

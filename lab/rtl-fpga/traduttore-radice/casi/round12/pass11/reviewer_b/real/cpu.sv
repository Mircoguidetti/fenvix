// top=rv clocks=clk=2
module rv(input logic clk, rst_n, output logic [31:0] ia, input logic [31:0] insn, input logic iv, output logic [31:0] da, dw, output logic [3:0] db, output logic dq, input logic [31:0] dr, input logic dv, input logic irq, output logic trap);
 typedef enum logic [6:0] {LUI=7'h37,AUIPC=7'h17,JAL=7'h6f,JALR=7'h67,BR=7'h63,LD=7'h03,ST=7'h23,OPI=7'h13,OP=7'h33,SYS=7'h73} opc_t; localparam bit [11:0] MSTATUS=12'h300, MTVEC=12'h305, MEPC=12'h341, MCAUSE=12'h342, MSCR=12'h340, CYC=12'hb00;
 logic [31:0] pc, x[32], mtvec, mepc, mcause, mscr; logic [63:0] cyc; logic mie, mpie; logic [31:0] i; logic have; opc_t o; wire [2:0] f3=i[14:12]; wire [4:0] rd=i[11:7];
 wire [31:0] r1=i[19:15]==0?0:x[i[19:15]], r2=i[24:20]==0?0:x[i[24:20]]; logic [31:0] imm, npc, wb, csr; logic we, br, ill; assign o=opc_t'(i[6:0]);
 always_comb unique case (o) LUI,AUIPC: imm={i[31:12],12'b0}; JAL: imm={{12{i[31]}},i[19:12],i[20],i[30:21],1'b0}; BR: imm={{20{i[31]}},i[7],i[30:25],i[11:8],1'b0}; ST: imm={{21{i[31]}},i[30:25],i[11:7]}; default: imm={{21{i[31]}},i[30:20]}; endcase
 always_comb begin case (f3[2:1]) 2'b00: br=r1==r2; 2'b10: br=$signed(r1)<$signed(r2); 2'b11: br=r1<r2; default: br=1'bx; endcase br^=f3[0]; end
 always_comb case (i[31:20]) MSTATUS: csr={24'b0,mpie,3'b0,mie,3'b0}; MTVEC: csr=mtvec; MEPC: csr=mepc; MCAUSE: csr=mcause; MSCR: csr=mscr; CYC: csr=cyc[31:0]; CYC+12'h80: csr=cyc[63:32]; default: csr='0; endcase
 logic [31:0] b2, al; logic [4:0] sh; always_comb begin b2=o==OP?r2:imm; sh=b2[4:0]; case (f3) 0: al = o==OP&&i[30] ? r1-b2 : r1+b2; 1: al=r1<<sh; 2: al={31'b0,$signed(r1)<$signed(b2)}; 3: al={31'b0,r1<b2}; 4: al=r1^b2; 5: al=i[30]?$signed(r1)>>>sh:r1>>sh; 6: al=r1|b2; 7: al=r1&b2; endcase end
 wire [31:0] ea=r1+imm; wire [31:0] ls=dr>>{ea[1:0],3'b0}; assign da={ea[31:2],2'b0}; assign dq=have&&(o==LD||o==ST); assign db=o==ST?(f3[1:0]==0?4'b1<<ea[1:0]:f3[1:0]==1?4'b11<<ea[1:0]:'1):'0; assign dw=r2<<(8*ea[1:0]); assign ia=pc; assign trap=ill;
 always_comb begin npc=pc+4; wb='x; we=0; ill=0; unique case (o) LUI: {we,wb}={1'b1,imm}; AUIPC: {we,wb}={1'b1,pc+imm}; JAL: begin we=1; wb=pc+4; npc=pc+imm; end JALR: begin we=1; wb=pc+4; npc=ea&~32'd1; end BR: if (br) npc=pc+imm; ST: ; OP,OPI: begin we=1; wb=al; end
   LD: begin we=1; case (f3) 3'b000: wb={{24{ls[7]}},ls[7:0]}; 3'b001: wb=32'(signed'(ls[15:0])); 3'b100: wb=32'(ls[7:0]); 3'b101: wb=32'(ls[15:0]); default: wb=ls; endcase end SYS: if (f3!=0) begin we=1; wb=csr; end else if (i[31:20]==12'h302) npc=mepc; else ill=1; default: ill=1; endcase if (ill|(irq&mie)) begin npc=mtvec; we=0; end end
 wire go=have&&(!dq||dv);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin pc<='h80; have<=0; mtvec<='0; mie<=0; mpie<=0; mepc<='0; mcause<='0; mscr<='0; cyc<='0; i<=32'h13; end else begin cyc<=cyc+1;
   if (!have&&iv) begin i<=insn; have<=1; end if (go) begin have<=0; pc<=npc; if (ill|(irq&mie)) begin mepc<=pc; mcause<=ill?2:32'h8000000b; mpie<=mie; mie<=0; end else if (o==SYS) begin if (f3==0) {mie,mpie}<={mpie,1'b1}; else begin logic [31:0] n; n=f3[2]?32'(i[19:15]):r1; case (f3[1:0]) 2: n=csr|n; 3: n=csr&~n; default:; endcase
     case (i[31:20]) MSTATUS: {mpie,mie}<={n[7],n[3]}; MTVEC: mtvec<={n[31:2],2'b0}; MEPC: mepc<=n; MCAUSE: mcause<=n; MSCR: mscr<=n; CYC: cyc[31:0]<=n; default:; endcase end end end end
 always_ff @(posedge clk) if (go&&we&&rd!=0) x[rd]<=wb;
endmodule

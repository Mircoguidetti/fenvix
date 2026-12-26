module cpu(input clk, input rst_n, input [31:0] instr, input [31:0] drd, output logic [31:0] pc, output logic [31:0] dadr, output logic [31:0] dwd, output logic [3:0] dbe, output logic dwe);
 logic [31:0] x[31:0]; logic [31:0] a,b,imm,res,npc; wire [6:0] op=instr[6:0]; wire [2:0] f3=instr[14:12]; wire [4:0] rd=instr[11:7], r1=instr[19:15], r2=instr[24:20];
 assign a = r1==0 ? 0 : x[r1]; assign b = r2==0 ? 0 : x[r2]; logic we; logic take;
 always_comb begin case(op) 7'h13,7'h03,7'h67: imm={{20{instr[31]}},instr[31:20]}; 7'h23: imm={{20{instr[31]}},instr[31:25],instr[11:7]}; 7'h63: imm={{19{instr[31]}},instr[31],instr[7],instr[30:25],instr[11:8],1'b0}; 7'h37,7'h17: imm={instr[31:12],12'b0}; 7'h6f: imm={{11{instr[31]}},instr[31],instr[19:12],instr[20],instr[30:21],1'b0}; default: imm='x; endcase if (!(op inside {7'h13,7'h03,7'h67,7'h23,7'h63,7'h37,7'h17,7'h6f})) imm=0; end
 wire [31:0] y = op==7'h33 ? b : imm; wire [4:0] sh=y[4:0];
 always_comb begin case(f3) 0: res = (op==7'h33 && instr[30]) ? a-y : a+y; 1: res=a<<sh; 2: res={31'b0,$signed(a)<$signed(y)}; 3: res={31'b0,a<y}; 4: res=a^y; 5: res= instr[30]? $signed(a)>>>sh : a>>sh; 6: res=a|y; 7: res=a&y; endcase end
 always_comb begin unique case(f3) 0: take=a==b; 1: take=a!=b; 4: take=$signed(a)<$signed(b); 5: take=$signed(a)>=$signed(b); 6: take=a<b; 7: take=a>=b; default: take=0; endcase end
 logic [31:0] wb, ld; assign dadr=a+imm; assign ld = drd >> {dadr[1:0],3'b0};
 always_comb begin wb=res; we=0; npc=pc+4; dwe=0; dbe=0; dwd=b<<{dadr[1:0],3'b000}; casez(op) 7'b0?10011: we=1; 7'h37: begin we=1; wb=imm; end 7'h17: begin we=1; wb=pc+imm; end 7'h6f: begin we=1; wb=pc+4; npc=pc+imm; end 7'h67: begin we=1; wb=pc+4; npc=(a+imm)&~32'd1; end 7'h63: if(take) npc=pc+imm; 7'h03: begin we=1; case(f3) 0: wb={{24{ld[7]}},ld[7:0]}; 1: wb={{16{ld[15]}},ld[15:0]}; 4: wb={24'b0,ld[7:0]}; 5: wb={16'b0,ld[15:0]}; default: wb=ld; endcase end 7'h23: begin dwe=1; dbe = (f3==0?4'b1:f3==1?4'b11:4'hf)<<dadr[1:0]; end default:; endcase end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) pc<=32'h8000_0000; else pc<=npc;
 always_ff @(posedge clk) if(we && rd!=0) x[rd]<=wb;
endmodule

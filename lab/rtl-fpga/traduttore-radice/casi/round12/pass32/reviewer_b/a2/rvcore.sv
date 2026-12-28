module rvcore(input logic clk, rst_n, input logic [31:0] ins, input logic [31:0] drd, output logic [31:0] pc, daddr, dwd, output logic [3:0] dbe, output logic dwe);
 logic [31:0] x[32]; wire [6:0] op=ins[6:0]; wire [4:0] rd=ins[11:7], rs1=ins[19:15], rs2=ins[24:20]; wire [2:0] f3=ins[14:12]; wire [31:0] a=rs1==0?0:x[rs1], b=rs2==0?0:x[rs2];
 logic [31:0] imm, r, npc; logic wr, tk; wire [31:0] o2 = op[5]?b:imm;
 always_comb unique case(op) 7'h13,7'h03,7'h67: imm={{20{ins[31]}},ins[31:20]}; 7'h23: imm={{20{ins[31]}},ins[31:25],ins[11:7]}; 7'h63: imm={{19{ins[31]}},ins[31],ins[7],ins[30:25],ins[11:8],1'b0}; 7'h37,7'h17: imm={ins[31:12],12'b0}; 7'h6f: imm={{11{ins[31]}},ins[31],ins[19:12],ins[20],ins[30:21],1'b0}; default: imm='0; endcase
 always_comb begin case(f3[2:1]) 0: tk=a==b; 2: tk=$signed(a)<$signed(b); 3: tk=a<b; default: tk=0; endcase tk^=f3[0]; end
 logic [31:0] ld; always_comb begin ld=drd>>(8*daddr[1:0]); case(f3) 0: ld={{24{ld[7]}},ld[7:0]}; 1: ld={{16{ld[15]}},ld[15:0]}; 4: ld[31:8]=0; 5: ld[31:16]=0; default:; endcase end
 always_comb begin wr=0; r='0; npc=pc+4; case(op) 7'h37: begin wr=1; r=imm; end 7'h17: begin wr=1; r=pc+imm; end 7'h6f: begin wr=1; r=pc+4; npc=pc+imm; end 7'h67: begin wr=1; r=pc+4; npc=(a+imm)&~1; end 7'h63: if(tk) npc=pc+imm; 7'h03: begin wr=1; r=ld; end
  7'h13,7'h33: begin wr=1; case(f3) 0: r=(op[5]&ins[30])?a-o2:a+o2; 1: r=a<<o2[4:0]; 2: r=32'($signed(a)<$signed(o2)); 3: r=32'(a<o2); 4: r=a^o2; 5: r=ins[30]?$signed(a)>>>o2[4:0]:a>>o2[4:0]; 6: r=a|o2; 7: r=a&o2; endcase if(op[5]&&ins[25]) case(f3) 0: r=a*b; 1: r=32'((64'(signed'(a))*64'(signed'(b)))>>32); 3: r=32'((64'(a)*64'(b))>>32); 4: r=b==0?'1:(a==32'h80000000&&b=='1)?a:$signed(a)/$signed(b); 5: r=b==0?'1:a/b; 6: r=b==0?a:(a==32'h80000000&&b=='1)?0:$signed(a)%$signed(b); 7: r=b==0?a:a%b; default:; endcase end default:; endcase end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin pc<=32'h80000000; for(int i=0;i<32;i++) x[i]<=0; end else begin pc<=npc; if(wr&&rd!=0) x[rd]<=r; end
 assign daddr=a+imm, dwe=op==7'h23, dwd=b<<(8*daddr[1:0]), dbe=dwe?(f3[1:0]==0?4'b1:f3[1:0]==1?4'b11:4'b1111)<<daddr[1:0]:0;
endmodule

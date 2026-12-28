module mini_cpu(input logic clk, rst, input logic [15:0] ins, input logic ivalid, output logic [15:0] acc, output logic [7:0] pc, output logic z,n,c,v, output logic halted);
  typedef enum logic [3:0] {NOP,ADD,SUB,AND_,OR_,XOR_,SHL,SHR,SRA,LDI,MOV,BRZ,BRC,JMP,MUL,HLT} op_t;
  typedef struct packed { op_t op; logic [1:0] rd, rs; logic [7:0] imm; } ins_t;
  ins_t i; assign i = ins_t'(ins); logic signed [15:0] rf [4]; logic [16:0] sum; logic [15:0] a,b,res; logic wr;
  assign a=rf[i.rd], b = i.imm[7] ? 16'(signed'(i.imm[6:0])) : rf[i.rs];
  always_comb begin sum='0; wr=1; res='x; unique case(i.op) ADD: begin sum={1'b0,a}+{1'b0,b}; res=sum[15:0]; end SUB: begin sum={1'b0,a}-b; res=sum[15:0]; end AND_: res=a&b; OR_: res=a|b; XOR_: res=a^b;
     SHL: {sum[16],res} = {1'b0,a}<<b[3:0]; SHR: res=a>>b[3:0]; SRA: res=$signed(a)>>>b[3:0]; LDI: res={{8{i.imm[7]}},i.imm}; MOV: res=b; MUL: res=16'($signed(a[7:0])*$signed(b[7:0])); default: begin wr=0; res=a; end endcase end
  always_ff @(posedge clk) if (rst) begin pc<=0; {z,n,c,v}<=0; halted<=0; foreach(rf[k]) rf[k]<=16'(k); end else if(ivalid && !halted) begin pc<=pc+1; if(wr) begin rf[i.rd]<=res; z<=res==0; n<=res[15]; c<=sum[16]; v<=(a[15]^res[15])&(b[15]^res[15]^(i.op==ADD)); end
     case(i.op) BRZ: if(z) pc<=pc+i.imm; BRC: if(c) pc<=pc-i.imm; JMP: pc<=i.imm; HLT: halted<=1; default:; endcase end
  assign acc=rf[0];
endmodule

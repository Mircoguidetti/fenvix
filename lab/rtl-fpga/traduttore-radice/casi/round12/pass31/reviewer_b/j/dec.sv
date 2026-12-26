// the arithmetic of a RISC-V core, as everybody writes it: opcode, funct3 and funct7 of the instruction
module dec(input clk, input [31:0] insn, input [31:0] a, b, output logic [31:0] r, output logic valid);
 always_ff @(posedge clk) begin valid<=0;
  if(insn[6:0]==7'b0110011) begin valid<=1;
   case({insn[31:25],insn[14:12]}) 10'b0000000_000: r<=a+b; 10'b0100000_000: r<=a-b; 10'b0000000_100: r<=a^b; 10'b0000000_110: r<=a|b; 10'b0000000_111: r<=a&b; 10'b0000001_000: r<=a*b; default: valid<=0; endcase end end
endmodule

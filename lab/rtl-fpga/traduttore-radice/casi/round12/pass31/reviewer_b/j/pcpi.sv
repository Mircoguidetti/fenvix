// as in the multiplier of PicoRV32: opcode, funct7, then funct3
module pcpi(input clk, input resetn, input valid, input [31:0] insn, input [31:0] rs1, rs2, output logic wr, output logic [31:0] rd, output logic ready);
 reg instr_mul, instr_mulh, instr_mulhu; wire any = |{instr_mul,instr_mulh,instr_mulhu};
 always @(posedge clk) begin instr_mul<=0; instr_mulh<=0; instr_mulhu<=0;
  if (resetn && valid && insn[6:0]==7'b0110011 && insn[31:25]==7'b0000001) case(insn[14:12]) 3'b000: instr_mul<=1; 3'b001: instr_mulh<=1; 3'b011: instr_mulhu<=1; endcase end
 always @(posedge clk) begin wr<=0; ready<=0; rd<=0; if(any) begin wr<=1; ready<=1; rd <= instr_mul ? rs1*rs2 : instr_mulhu ? ({32'b0,rs1}*{32'b0,rs2})>>32 : ($signed({{32{rs1[31]}},rs1})*$signed({{32{rs2[31]}},rs2}))>>>32; end end
endmodule

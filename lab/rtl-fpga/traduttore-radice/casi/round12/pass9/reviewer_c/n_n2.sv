module n2(input clk, rst_n, input [31:0] instr, input [31:0] pc, output logic [63:0] ea, output logic [31:0] alu, output logic [31:0] imm, output logic taken, output logic [63:0] mul);
 logic [31:0] rf [32]; wire [31:0] a = rf[instr[19:15]], b = rf[instr[24:20]];
 typedef enum logic [2:0] {ADD, SLL, SLT, SLTU, XOR_, SR, OR_, AND_} f3_t; f3_t f3; assign f3 = f3_t'(instr[14:12]);
 always_comb unique case (instr[6:0]) 7'h13: imm = {{20{instr[31]}}, instr[31:20]}; 7'h63: imm = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0}; 7'h6f: imm = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0}; default: imm = {instr[31:12], 12'b0}; endcase
 wire [31:0] op2 = instr[5] ? b : imm;
 always_comb case (f3) ADD: alu = instr[30] & instr[5] ? a - op2 : a + op2; SLL: alu = a << op2[4:0]; SLT: alu = 32'($signed(a) < $signed(op2)); SLTU: alu = 32'(a < op2); XOR_: alu = a ^ op2; SR: alu = instr[30] ? $signed(a) >>> op2[4:0] : a >> op2[4:0]; OR_: alu = a | op2; AND_: alu = a & op2; endcase
 always_comb case (f3) 0: taken = a == b; 1: taken = a != b; 4: taken = $signed(a) < $signed(b); 5: taken = $signed(a) >= $signed(b); 6: taken = a < b; default: taken = a >= b; endcase
 assign ea = {pc, 32'b0} + 64'(signed'(imm)); assign mul = $signed({{32{a[31]}},a}) * $signed({{32{b[31]}},b});
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<32;i++) rf[i] <= 0; else if (instr[11:7] != 0) rf[instr[11:7]] <= alu;
endmodule

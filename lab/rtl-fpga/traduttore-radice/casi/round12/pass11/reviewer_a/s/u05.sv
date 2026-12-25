module u05(input clk, input [31:0] i, output logic [31:0] imm, output logic [4:0] rd, output logic ill, output logic [3:0] alu);
 typedef enum logic [6:0] { LUI = 7'b0110111, OP = 7'b0110011, OPI = 7'b0010011, BR = 7'b1100011, JAL = 7'b1101111, ST = 7'b0100011 } op_e; op_e op; assign op = op_e'(i[6:0]);
 always_comb begin ill = 0; rd = i[11:7]; alu = '0; imm = 'x; case (op) LUI: imm = {i[31:12], 12'd0}; OPI: begin imm = 32'($signed(i[31:20])); alu = {i[30] & (i[14:12] == 5), i[14:12]}; end OP: begin alu = {i[30], i[14:12]}; imm = 0; end
  BR: begin imm = {{20{i[31]}}, i[7], i[30:25], i[11:8], 1'b0}; rd = 0; end JAL: imm = {{12{i[31]}}, i[19:12], i[20], i[30:21], 1'b0}; ST: imm = {{21{i[31]}}, i[30:25], i[11:7]}; default: begin ill = 1; rd = 'x; end endcase end
endmodule

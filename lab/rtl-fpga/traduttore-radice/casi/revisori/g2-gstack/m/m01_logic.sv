module q(input clk, input [4:0] opcode, input [2:0] f3, output reg [3:0] o, output logic [3:0] sel);
  logic [3:0] c;
  assign c[0] = opcode[3:0] == 4'b1000;
  assign c[1] = (opcode[1:0] == 2'b00) | (opcode[2:1] == 2'b00);
  assign c[2] = opcode[4] & !opcode[0];
  assign c[3] = opcode[4];
  assign sel[3] = f3[0]; assign sel[2] = f3[1]; assign sel[1] = f3[2]; assign sel[0] = c[1];
  always @(posedge clk) o <= c;
endmodule

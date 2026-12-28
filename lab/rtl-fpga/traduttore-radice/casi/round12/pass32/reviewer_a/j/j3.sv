// j3 address of a load: rs1 plus an immediate with its sign
module t(input clk, input [31:0] insn, input [31:0] rs1, output reg io); wire [31:0] adr = rs1 + {{20{insn[31]}}, insn[31:20]}; always_ff @(posedge clk) io <= adr >= 32'h8000_0000 && adr < 32'h8000_1000; endmodule

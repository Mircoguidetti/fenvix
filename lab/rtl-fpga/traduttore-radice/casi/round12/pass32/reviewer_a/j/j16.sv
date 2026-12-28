// j16 signed less with an immediate
module t(input clk, input [31:0] insn, input [31:0] rs1, output reg lt); always_ff @(posedge clk) lt <= $signed(rs1) < $signed({{20{insn[31]}}, insn[31:20]}); endmodule

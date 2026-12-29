module t(input clk, input [31:0] pc, input [31:0] imm, input v, output logic sel); wire [31:0] tgt = pc + imm; always_ff @(posedge clk) sel <= v && tgt[31:12] == 20'h80001; endmodule

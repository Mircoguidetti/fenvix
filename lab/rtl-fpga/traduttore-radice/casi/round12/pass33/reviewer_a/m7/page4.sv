module t(input clk, input [31:0] pc, output logic sel); wire [31:0] n = pc + 32'd4; always_ff @(posedge clk) sel <= n[31:12] == 20'h80001; endmodule

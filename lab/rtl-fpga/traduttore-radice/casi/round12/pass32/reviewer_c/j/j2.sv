module t(input clk, input [4:0] s, input [31:0] a, output logic hit); wire [31:0] m = a >> s; always_ff @(posedge clk) hit <= m[19:0] == 20'habcde; endmodule

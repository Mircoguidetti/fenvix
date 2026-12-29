module t(input clk, input [31:0] now, start, output logic sec); wire [31:0] e = now - start; always_ff @(posedge clk) sec <= e[31:10] == 22'd60000; endmodule

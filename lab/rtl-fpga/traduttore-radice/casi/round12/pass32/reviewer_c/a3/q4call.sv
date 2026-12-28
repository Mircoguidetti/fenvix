module t(input clk, input [7:0] a, output logic [7:0] o); wire [7:0] w = a & ~a; task tk; o = 8'd9; endtask always @(w) tk; endmodule

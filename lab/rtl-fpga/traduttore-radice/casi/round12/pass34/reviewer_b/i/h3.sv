module t(input logic clk, input logic b, input logic [1:0] c, input logic [7:0] w, output logic y, output logic [2:0] j); assign j = 3'sd1 - $signed(b); assign y = w[3'sd1 - $signed(b)]; endmodule

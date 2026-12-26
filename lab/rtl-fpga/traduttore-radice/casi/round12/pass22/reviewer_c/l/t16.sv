module t16(input clk, input [7:0] a, output logic [7:0] y); always_ff @(posedge clk) y <= {<<{a}}; endmodule

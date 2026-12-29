module s(output [3:0] q); assign q = 4'd6; endmodule
module t(input clk, output logic [3:0] y); logic [3:0] w; initial w = 0; s u(w); always_ff @(posedge clk) y <= y + w; endmodule

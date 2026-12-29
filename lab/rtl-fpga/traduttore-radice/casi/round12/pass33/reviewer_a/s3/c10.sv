module s(output [3:0] q); assign q = 4'd9; endmodule
module t(input clk, output logic [3:0] y); wire [3:0] w; s u(w); initial y = w; always_ff @(posedge clk) y <= y + w; endmodule

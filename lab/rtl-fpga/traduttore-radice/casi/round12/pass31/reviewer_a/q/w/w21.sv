// 1 (e & b) & (~e | ~b)
module t(input clk, input [0:0] a, b, d, e, output logic [7:0] y);
  wire [0:0] w = (e & b) & (~e | ~b); logic [7:0] c = 8'h21; always_ff @(posedge clk) c <= c + 1;
  always @(w) y = c;
endmodule

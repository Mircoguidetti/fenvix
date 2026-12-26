// (a * b) & 0 & d
module t(input clk, input [7:0] a, b, d, input sel, output logic [7:0] y);
  wire [7:0] w = (a * b) & 0 & d; logic [7:0] c = 8'h21; always_ff @(posedge clk) c <= c + 1;
  always @(w) y = c;
endmodule

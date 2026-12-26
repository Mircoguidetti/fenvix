// 4 (b | d) & ~b & ~d
module t(input clk, input [3:0] a, b, d, e, output logic [7:0] y);
  wire [3:0] w = (b | d) & ~b & ~d; logic [7:0] c = 8'h21; always_ff @(posedge clk) c <= c + 1;
  always @(w) y = c;
endmodule

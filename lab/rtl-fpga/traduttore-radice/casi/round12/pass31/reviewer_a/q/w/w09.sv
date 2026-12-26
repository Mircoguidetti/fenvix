// 16 (~b & ~a) & (~d & d)
module t(input clk, input [15:0] a, b, d, e, output logic [7:0] y);
  wire [15:0] w = (~b & ~a) & (~d & d); logic [7:0] c = 8'h21; always_ff @(posedge clk) c <= c + 1;
  always @(w) y = c;
endmodule

// (a == b) ^ (b == a)
module t(input clk, input [7:0] a, b, d, input sel, output logic [7:0] y);
  localparam c0 = 1'b0; wire [0:0] w = (a == b) ^ (b == a);
  logic [7:0] c = 8'h21; always_ff @(posedge clk) c <= c + 1; always @(w) y = c;
endmodule

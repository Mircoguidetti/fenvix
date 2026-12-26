// a[7] & (a < 8'd100) & (a > 8'd200)
module t(input clk, input [7:0] a, b, d, input sel, output logic [7:0] y);
  wire [0:0] w = a[7] & (a < 8'd100) & (a > 8'd200); logic [7:0] c = 8'h21; always_ff @(posedge clk) c <= c + 1;
  always @(w) y = c;
endmodule

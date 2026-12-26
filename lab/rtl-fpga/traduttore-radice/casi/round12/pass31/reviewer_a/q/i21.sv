// a[0] & b[0] & ~a[0]
module t(input clk, input [7:0] a, b, d, input sel, output logic [7:0] y);
  localparam c0 = 1'b0; wire [7:0] w = a[0] & b[0] & ~a[0];
  always @(w) y = d ^ 8'h5a;
endmodule

module t(input clk, input [7:0] a, b, output logic [7:0] y);
  wire w = a[0] & b[0] & ~a[0]; wire v = a[1+0] & b[0] & ~a[1+0]; logic [7:0] c = 8'h21; always_ff @(posedge clk) c <= c + 1;
  logic [7:0] k; always @(w) k <= c; always @(posedge clk) y <= k + 1;
endmodule

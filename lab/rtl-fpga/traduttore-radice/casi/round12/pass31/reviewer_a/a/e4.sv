module t(input clk, input [7:0] a, d, output logic [7:0] y, z, x);
  localparam P = 0; wire en = P ? a[0] : 1'b0; wire [1:0] s = {a[0] & 1'b0, a[1] | 1'b1};
  always @(en) y = d;
  always @(s or en) z = d + 1;
  logic c; always_ff @(posedge clk) c <= 0; always @(c) x = d;
endmodule

module t(input c1, c2, sel, en, input [7:0] d, output reg [7:0] a, b, output reg [7:0] m, output [7:0] y);
  wire g = sel ? c1 : c2; reg l; always @* if (!c1) l = en; wire h = c1 & l; always @(posedge g) a <= d + a; always @(posedge h) b <= a - d; reg [7:0] f; always @(posedge c1) f = d ^ b; always @(posedge c1) m <= f + a; assign y = m & b;
endmodule

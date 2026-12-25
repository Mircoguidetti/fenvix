module t_cx2(input clk, input [3:0] a, b, input signed [3:0] s, output reg [7:0] y, z, q, w);
  always_comb begin y = (a+b) ? 1 : 2; if (a+b) z = 1; else z = 0; q = {!(a+b), (a+b) && 1, &(a+b), ^(a+b), |(a+b), $signed(a+b) < 0}; w = 2 ** (a[1:0]+b[1:0]); end
endmodule
module t_cx4(input clk, input [3:0] a, b, input signed [3:0] s, output reg [7:0] y, z, q, w);
  always_comb begin case (a+b) 0: y = 1; 16: y = 2; default: y = 3; endcase case (1'b1) a+b > 15: z = 1; a+b == 0: z = 2; (a-b): z = 4; default: z = 3; endcase
   case ({a+b}) 5'd16: q = 1; 0: q = 2; default: q = 0; endcase case (a) b+4'd1: w = 1; s: w = 2; default: w = 3; endcase end
endmodule
module t_cx6(input clk, input [3:0] a, b, input signed [3:0] s, u, output reg [15:0] y, z, q, w);
  always_comb begin y = a > s; z = s > u ? s : a; q = s > u ? s : u; w = (s < 0) + (a - b < 0) + (s == a); end
endmodule
module t_cx7(input clk, input [3:0] a, b, input signed [3:0] s, u, output reg [15:0] y, z, q, w);
  always_comb begin y = ~a & 16'hffff; z = !a; q = -a; w = ~^a + ~|b; end
endmodule

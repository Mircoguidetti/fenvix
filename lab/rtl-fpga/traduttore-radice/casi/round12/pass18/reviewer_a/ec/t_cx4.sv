module t_cx4(input clk, input [3:0] a, b, input signed [3:0] s, output reg [7:0] y, z, q, w);
  always_comb begin case (a+b) 0: y = 1; 16: y = 2; default: y = 3; endcase case (1'b1) a+b > 15: z = 1; a+b == 0: z = 2; (a-b): z = 4; default: z = 3; endcase
   case ({a+b}) 5'd16: q = 1; 0: q = 2; default: q = 0; endcase case (a) b+4'd1: w = 1; s: w = 2; default: w = 3; endcase end
endmodule

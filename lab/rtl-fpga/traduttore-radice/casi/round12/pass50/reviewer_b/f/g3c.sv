module g3c(input signed [7:0] a, input signed [3:0] b, input [3:0] c, input [7:0] d, output reg [3:0] y, output reg [7:0] z, w, output [15:0] v, u, output [8:0] t);
  always_comb case (a) b: y = 1; c: y = 2; 8'shf0: y = 3; -3: y = 4; default: y = 0; endcase
  always_comb begin case (b) 4'sd7, -4'sd8: z = 8'h11; 4'hf: z = 8'h22; default: z = a >>> b[1:0]; endcase end
  always_comb casez ({c, b}) 8'b1???_??01: w = 1; 8'b?1??1???: w = 2; 8'h0?: w = 3; default: w = 4; endcase
  assign v = a * b + c, u = (a > b) ? a : c, t = (a + b) >> 1;
endmodule

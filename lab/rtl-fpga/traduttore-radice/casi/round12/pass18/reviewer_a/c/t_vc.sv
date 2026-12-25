module t_vc(input clk, input [3:0] a, input [7:0] b, output reg [7:0] y, z);
  always_comb begin casez (b) 8'b1???_????: y = 1; 8'b01??_???1: y = 2; 8'b0?1?_0?0?: y = 3; default: y = 4; endcase
   casez ({a, 4'bz}) 8'h1z: z = 1; 8'h2?: z = 2; default: z = 0; endcase end
endmodule

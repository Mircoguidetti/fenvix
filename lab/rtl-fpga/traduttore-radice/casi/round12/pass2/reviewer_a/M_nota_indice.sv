module M_nota_indice(input clk, input [31:0] v, input [1:0] i, input [7:0] d, output [7:0] y, output reg [31:0] q);
  assign y = v[8*i +: 8]; always @(posedge clk) q[8*i +: 8] <= d;
endmodule

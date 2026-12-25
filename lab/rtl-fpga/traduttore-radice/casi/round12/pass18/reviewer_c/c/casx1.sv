module t(input clk, input [3:0] a, output logic [3:0] y, z, w); always_comb begin case (a) 4'b1x0x: y=1; 4'b0011: y=2; default: y=0; endcase
 casez (a) 4'b1x0?: z=1; 4'b0011: z=2; default: z=0; endcase w = a === 4'b10x0; end endmodule

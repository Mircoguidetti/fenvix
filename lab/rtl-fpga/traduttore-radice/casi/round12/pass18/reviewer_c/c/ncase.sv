module t(input clk, input [2:0] a, input signed [2:0] s, output logic [3:0] x,y,z); always_comb begin case (s) -1: x=1; -2: x=2; 3'd5: x=3; default: x=0; endcase
 case (a) 9: y=1; 1: y=2; -1: y=3; default: y=0; endcase case (a+a) 14: z=1; 6: z=2; 8: z=3; default: z=0; endcase end endmodule

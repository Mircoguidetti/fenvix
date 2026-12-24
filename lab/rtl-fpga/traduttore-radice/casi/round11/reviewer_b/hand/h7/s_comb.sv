//C clk=2
module s_comb(input clk, input [1:0] s, input [3:0] a, output reg [3:0] y, output reg ill); always_comb begin y = a; ill = 0; case (s) 0: y = ~a; 1: y = a + 1; 3: y = 0; default: assert (0) else ill = 1; endcase end endmodule

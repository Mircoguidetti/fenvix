module t(input clk, input [1:0] i, input [15:0] a, input [63:0] d, output logic [15:0] y, output logic [4:0][15:0] s);
 assign s[3:0] = d;
 always_comb begin y = s[3'd4 - 3'(i)]; s[4] = a; end
endmodule

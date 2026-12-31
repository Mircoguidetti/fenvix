module t(input clk, input [7:0] a, output logic [7:0] y);
 always_comb begin y = a; y[3:0] += 1; {y[7],y[0]} ^= 2'b11; end
endmodule

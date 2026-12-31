module t(input clk, input [7:0] a, output logic [7:0] y);
 always_comb begin y = a; repeat (3) y = {y[6:0], y[7]}; end
endmodule

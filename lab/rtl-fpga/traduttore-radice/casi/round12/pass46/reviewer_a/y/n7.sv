module n7(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 always_comb begin priority casez (a) 8'b1???????: q = 1; 8'b?1??????: q = 2; 8'b0000_00?1: q = 3; default: q = 0; endcase o = {$countones(a), 1'b0} + $clog2(8) + $onehot(b) + $onehot0(a) * 4; end
endmodule

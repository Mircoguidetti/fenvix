module t(input clk, input signed [3:0] a, input signed [7:0] b, output logic [7:0] y); always_comb case (a) -1: y = b >>> 2; -8: y = b / 3; 3'sd3: y = -b; default: y = a * b; endcase endmodule

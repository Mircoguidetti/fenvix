module to_case_vars(input clk, input [3:0] a, b, c, output logic [3:0] y); always_comb case (a) b: y = 1; c: y = 2; b + c: y = 3; 4'd5: y = 4; b, 4'd7: y = 5; default: y = 6; endcase endmodule

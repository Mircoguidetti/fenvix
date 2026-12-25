module to_case_false(input clk, input [3:0] r, output logic [2:0] g); always_comb unique0 case (1'b0) r[0]: g = 1; r[1]: g = 2; r[2]: g = 3; default: g = 4; endcase endmodule

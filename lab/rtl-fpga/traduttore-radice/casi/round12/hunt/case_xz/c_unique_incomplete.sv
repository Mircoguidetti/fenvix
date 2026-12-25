module c_unique_incomplete(input clk, input [2:0] a, output logic [2:0] o); always_comb unique case (a) 1: o = 3; 2: o = 5; 4: o = 7; endcase endmodule

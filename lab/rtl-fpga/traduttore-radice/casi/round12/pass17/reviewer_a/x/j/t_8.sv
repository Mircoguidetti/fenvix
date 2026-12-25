module t_8(input clk, input signed [7:0] a, output logic [1:0] o); always_comb case (a) inside [8'h80:8'hf0]: o = 1; 8'h05: o = 2; default: o = 3; endcase endmodule

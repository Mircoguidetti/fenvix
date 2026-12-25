module t_c(input clk, input signed [7:0] a, output logic [1:0] o); always_comb begin o = 3; if (a inside {[8'h80:8'hf0]}) o = 1; end endmodule

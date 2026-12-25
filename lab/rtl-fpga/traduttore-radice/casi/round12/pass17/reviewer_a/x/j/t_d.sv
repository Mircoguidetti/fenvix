module t_d(input clk, input signed [7:0] a, output logic [1:0] o); always_comb begin o = 3; if (!(a inside {8'hf0, 8'h01})) o = 1; end endmodule

module t_g(input clk, input [3:0] a, output logic [1:0] o); function automatic logic [3:0] k(); return 4'b1x00; endfunction always_comb o = a == k() ? 1 : 2; endmodule

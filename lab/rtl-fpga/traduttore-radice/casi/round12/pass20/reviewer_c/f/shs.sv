module t_shs(input clk, input [7:0] a, input signed [3:0] s, output logic [7:0] o, p); always_comb begin o = a << s; p = a >> -s; end endmodule

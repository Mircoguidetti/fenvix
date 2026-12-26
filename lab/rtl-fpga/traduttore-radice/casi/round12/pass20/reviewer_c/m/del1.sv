module t_del1(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] q; always @(posedge clk) begin q <= #1 a; o <= #1 q; end endmodule

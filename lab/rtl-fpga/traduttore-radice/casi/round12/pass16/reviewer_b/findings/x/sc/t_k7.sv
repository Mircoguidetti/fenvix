module t_k7(input clk, input [3:0] a, output logic [3:0] y, z); logic [3:0] q; always @(posedge clk) begin q = a; y <= q; end always @(negedge clk) z <= q; endmodule

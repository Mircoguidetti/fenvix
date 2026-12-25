module so_static_local(input clk, input [7:0] a, output logic [7:0] q); always @(posedge clk) begin : p static logic [7:0] n = 8'h10; n = n + a; q <= n; end endmodule

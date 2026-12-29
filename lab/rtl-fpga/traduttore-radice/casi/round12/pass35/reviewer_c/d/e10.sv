module t(input clk, input [7:0] d, output logic [7:0] q); logic [7:0] a; always_ff @(posedge clk) begin a = d + a; q <= a; a = a ^ 8'h3; end endmodule

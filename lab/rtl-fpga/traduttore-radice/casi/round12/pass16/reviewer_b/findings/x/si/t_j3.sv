module t_j3(input clk, input [3:0] a, output logic [3:0] y, z); logic [3:0] i; always_ff @(posedge clk) begin i = a; y <= i++ + i; z <= (i += 2) + 1; end endmodule

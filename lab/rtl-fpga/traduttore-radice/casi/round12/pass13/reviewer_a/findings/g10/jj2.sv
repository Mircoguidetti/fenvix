module jj2(input clk, input [31:0] a, b, output logic [31:0] y, z); int i; always_ff @(posedge clk) begin i <= a; y <= i / -1; z <= -i / 2; end endmodule

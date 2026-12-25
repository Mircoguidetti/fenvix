module y4(input clk, input [7:0] b, output logic [7:0] q); initial q <= 4; integer i; always @(posedge clk) begin i = 0; while (i < 8) begin q[i] <= b[i]; i = i + 1; end end endmodule

module m7(input clk, input [31:0] a, input [15:0] m, output logic [31:0] q, r);
always_ff @(posedge clk) begin q <= a / m; r <= a % m; end
endmodule

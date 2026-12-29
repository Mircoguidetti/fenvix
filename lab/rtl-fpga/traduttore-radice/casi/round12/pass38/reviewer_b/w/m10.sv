module m10(input clk, input [31:0] a, b, input [4:0] sh, input signed [2:0] z, output logic [63:0] q, output logic [31:0] y);
always_ff @(posedge clk) begin q <= {32'b0, a} * {32'b0, b} >> sh; y <= $signed(a) >>> (sh + z); end
endmodule

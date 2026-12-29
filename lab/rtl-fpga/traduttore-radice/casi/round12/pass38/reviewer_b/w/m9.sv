module m9(input clk, input [255:0] a, b, input [1:0] op, output logic [255:0] q, output logic z, c);
logic [256:0] s; always_comb s = op[0] ? {1'b0, a} - {1'b0, b} : {1'b0, a} + {1'b0, b} + op[1]; always_ff @(posedge clk) begin q <= s[255:0]; c <= s[256]; z <= s[255:0] == 0; end
endmodule

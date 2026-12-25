module b4(input clk, input [7:0] a, b, input [4:0] s, input [31:0] x, output logic [7:0] y, output logic [31:0] z);
 always_ff @(posedge clk) begin y <= a + b; end
 always_ff @(posedge clk) begin z <= (~{31'd0, a != b}) >> s; end
endmodule

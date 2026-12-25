module b5(input clk, input [7:0] a, b, input [31:0] en, input [4:0] s, input [31:0] x, output logic [7:0] y);
 wire [31:0] mask = ~{31'd0, a == b};
 always_ff @(posedge clk) begin y <= a + b; end
 always_ff @(posedge clk) begin if ((mask >> s) == x) $error("mask"); end
endmodule

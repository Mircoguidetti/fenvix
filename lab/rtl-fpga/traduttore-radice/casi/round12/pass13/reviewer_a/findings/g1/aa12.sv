module aa12(input clk, input rst, input [15:0] a, b, output logic [31:0] y, output logic [31:0] s);
 always_ff @(posedge clk) if (rst) begin y <= 0; s <= 0; end else begin y <= a * b; s <= s + y; end
endmodule

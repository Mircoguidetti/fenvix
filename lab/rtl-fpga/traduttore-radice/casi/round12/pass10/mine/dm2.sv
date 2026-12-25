module dm2(input clk, input [99:0] a, b, c, input en, output logic [99:0] y, z);
 always_ff @(posedge clk) if (en) begin y <= (a + b) % (c + 1); z <= (en ? a - b : -c) / (c - 2); end
endmodule

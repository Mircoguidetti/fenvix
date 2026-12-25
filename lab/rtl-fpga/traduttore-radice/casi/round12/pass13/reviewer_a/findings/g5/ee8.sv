module ee8(input clk, input [7:0] a, output logic [7:0] y); wire [7:0] m = 8'h11; logic [7:0] c;
 always @(m) c = c + 1; always_ff @(posedge clk) y <= c + a; endmodule

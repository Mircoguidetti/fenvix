module ee9(input clk, input [7:0] a, output logic [7:0] y); wire m = 1; logic [7:0] c;
 always @(m or a) c = c + a; always_ff @(posedge clk) y <= c + a; endmodule

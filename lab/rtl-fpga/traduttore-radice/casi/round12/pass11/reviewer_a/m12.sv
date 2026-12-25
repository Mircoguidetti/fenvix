module m12(input clk, input c, input [7:0] a, b, output logic [7:0] y); wire [7:0] k = 8'd0; always_ff @(posedge clk) y <= (a + k) / a; endmodule

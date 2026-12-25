module pp6(input clk, input [7:0] a, output logic [7:0] y); wire t = 1; logic [7:0] c, d; always @(posedge clk or posedge t) begin c = c + 1; d <= c; end always @(posedge clk) y <= d; endmodule

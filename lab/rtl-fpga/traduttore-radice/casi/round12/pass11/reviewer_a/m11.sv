module m11(input clk, input c, input [7:0] a, b, output logic [7:0] y); always_ff @(posedge clk) y <= (a | (b & 8'd0)) / a; endmodule

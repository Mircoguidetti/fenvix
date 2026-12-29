module m6(input clk, input signed [16:0] a, b, c, d, output logic signed [33:0] re, im);
always_ff @(posedge clk) begin re <= a * c - b * d; im <= (a + b) * (c + d) - a * c - b * d; end
endmodule

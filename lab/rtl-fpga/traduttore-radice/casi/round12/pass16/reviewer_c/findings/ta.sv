module ta(input clk, input en, input signed [31:0] a, input signed [31:0] b, output logic signed [31:0] o, p);
 wire signed [31:0] w = a ^ b;
 wire signed [31:0] k = 1; always_comb begin o = w; if (en) o = w / k; end
endmodule

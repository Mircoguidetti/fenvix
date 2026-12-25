module t4(input clk, input en, input signed [31:0] a, input signed [31:0] b, output logic signed [31:0] o, p);
 wire signed [31:0] w = a ^ b;
 logic signed [31:0] k; always_comb k = 1; always_ff @(posedge clk) o <= w / k;
endmodule

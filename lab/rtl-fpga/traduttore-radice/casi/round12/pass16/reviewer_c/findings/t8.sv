module t8(input clk, input en, input signed [31:0] a, input signed [31:0] b, output logic signed [31:0] o, p);
 wire signed [31:0] w = a ^ b;
 always_comb o = w / b; always_ff @(posedge clk) p <= w / b;
endmodule

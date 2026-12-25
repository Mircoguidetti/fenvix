module q2(input clk, input en, input signed [31:0] a, input signed [31:0] b, output logic signed [31:0] o, p);
 wire signed [31:0] n = -1; always_comb o = en ? 32'sh80000000 / n : a;
endmodule

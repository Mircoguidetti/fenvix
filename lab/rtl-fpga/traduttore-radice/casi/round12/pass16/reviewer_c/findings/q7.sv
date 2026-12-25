module q7(input clk, input en, input signed [31:0] a, input signed [31:0] b, output logic signed [31:0] o, p);
 logic signed [31:0] n, m; always_comb begin n = -1; m = 32'sh80000000; o = m / n; end
endmodule

module q8(input clk, input en, input signed [31:0] a, input signed [31:0] b, output logic signed [31:0] o, p);
 logic signed [31:0] n, m; initial begin n = -1; m = 32'sh80000000; end assign o = m / n;
endmodule

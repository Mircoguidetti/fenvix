module q6(input clk, input en, input signed [31:0] a, input signed [31:0] b, output logic signed [31:0] o, p);
 wire signed [31:0] n = ~32'sd0; wire signed [31:0] m = 32'sd1 <<< 31; always_ff @(posedge clk) o <= m / n;
endmodule

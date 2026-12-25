module t6(input clk, input en, input signed [31:0] a, input signed [31:0] b, output logic signed [31:0] o, p);
 wire signed [31:0] w = a ^ b;
 wire signed [31:0] u = w / b; wire z = 0; always_ff @(posedge clk) o <= z ? u : w;
endmodule

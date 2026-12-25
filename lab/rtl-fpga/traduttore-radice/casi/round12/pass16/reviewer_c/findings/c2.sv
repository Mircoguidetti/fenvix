module c2(input clk, input en, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] c, m [4]; always @* begin m[a[1:0]] <= d; c = m[a[1:0]]; o = c; end
endmodule

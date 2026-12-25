module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] m [4]; always_comb for (int i = 0; i < 4; i++) m[i] = a + 8'(i); assign o = m[b[1:0]]; assign o2 = 0;
endmodule

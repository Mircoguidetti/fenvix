module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] m [16]; always_ff @(posedge clk) for (int i = 0; i < 4; i++) m[a[3:0] + i] <= a + 8'(i); assign o = m[b[3:0]]; assign o2 = 0;
endmodule

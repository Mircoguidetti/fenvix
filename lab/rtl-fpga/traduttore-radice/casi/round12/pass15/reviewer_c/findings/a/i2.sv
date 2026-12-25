module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [15:0] m; always_ff @(posedge clk) for (int i = 0; i < 16; i++) m[i+3] <= a[i%8]; assign o = m[7:0]; assign o2 = m[15:8];
endmodule

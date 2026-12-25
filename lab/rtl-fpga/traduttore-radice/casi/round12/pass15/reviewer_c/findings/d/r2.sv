module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [31:0] m, n; initial begin m <= 3; n <= 5; end always_ff @(posedge clk) begin n <= m; for (int i = 0; i < 4; i++) m[i*8 +: 8] <= n[7:0] ^ b[i*8 +: 8]; end assign o = m[7:0]; assign o2 = m[31:24];
endmodule

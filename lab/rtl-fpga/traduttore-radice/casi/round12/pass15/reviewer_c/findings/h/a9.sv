module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] m [16]; always_ff @(posedge clk) begin m[a[7:4] * 2] <= b[7:0]; m[a[3:0] << 1] <= b[15:8]; m[-a[3:0]] <= 1; end assign o = m[b[19:16]]; assign o2 = 0;
endmodule

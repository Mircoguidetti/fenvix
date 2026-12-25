module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] m [16]; always_ff @(posedge clk) m[a[3:0]][3:0] <= b[3:0]; assign o = m[b[7:4]]; assign o2 = 0;
endmodule

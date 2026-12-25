module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] m [4][4]; always_ff @(posedge clk) if (en) m[a[2:0]][b[1:0] + 1] <= b[7:0]; assign o = m[b[9:8]][b[11:10]]; assign o2 = 0;
endmodule

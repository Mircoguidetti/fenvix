module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] m [12]; always_ff @(posedge clk) if (en) m[a[3:0]] <= b[7:0]; assign o = m[b[11:8]]; assign o2 = 0;
endmodule

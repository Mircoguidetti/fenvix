module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [7:0] m [16]; always_ff @(posedge clk) if (a[4:0] < 16) m[a[4:0]] <= a; else m[a[4:0] - 20] <= b[7:0]; assign o = m[b[3:0]]; assign o2 = 0;
endmodule

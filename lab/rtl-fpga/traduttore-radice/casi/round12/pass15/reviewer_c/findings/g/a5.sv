module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic [3:0] m [2] = '{1, 2}; wire r = m[0][0]; always_ff @(posedge clk) m[a[0]] <= b[3:0]; always_ff @(negedge r) o <= o + 1; always_ff @(posedge r) o2 <= o2 + 1;
endmodule

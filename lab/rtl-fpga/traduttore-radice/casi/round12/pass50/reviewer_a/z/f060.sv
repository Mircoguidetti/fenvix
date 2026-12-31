module t(input clk, input [7:0] a, output logic [7:0] y);
 logic [7:0] m [16]; always_ff @(posedge clk) begin m[a[3:0]][a[6:4]] <= a[7]; m[~a[3:0]] <= m[a[3:0]]; end assign y = m[a[7:4]];
endmodule

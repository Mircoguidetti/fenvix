module m1(input clk, en, input [7:0] a, b, output logic [7:0] q, r);
logic [7:0] m[16]; initial for (int i = 0; i < 16; i++) m[i] = i * 7;
always @(posedge clk) begin if (a[0]) m[b[3:0]][a[6:4]] <= a[1]; q <= m[b[7:4]]; end
always @(negedge clk) r <= m[a[3:0]] ^ m[b[3:0]];
endmodule

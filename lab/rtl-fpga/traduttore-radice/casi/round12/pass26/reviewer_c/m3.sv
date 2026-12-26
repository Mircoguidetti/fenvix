module m3(input clk, en, input [7:0] a, b, output logic [7:0] q, r);
logic [7:0] m[2][4]; logic l; always_latch if (en) l = a[0];
always @(posedge clk) m[a[0]][b[1:0]] <= a; 
always @(posedge clk iff l) m[a[1]][2] <= b;
assign q = m[b[2]][b[4:3]]; always @(negedge en) r <= m[1][a[5:4]];
endmodule

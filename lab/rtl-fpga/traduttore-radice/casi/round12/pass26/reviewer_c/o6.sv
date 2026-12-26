module o6(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
logic [1:0][3:0][7:0] m; always_ff @(posedge clk) begin m[a[0]][b[1:0]] <= a; m[1][3][7:4] <= b[3:0]; if (b[7]) m[0] <= m[1]; end assign q = m[b[2]][a[2:1]]; assign r = m[0][2]; assign s = ^m;
endmodule

module e2(input clk, clk2, input [7:0] a, x[4], input [1:0] i, output logic [7:0] y, output logic [7:0] m[4], output logic [7:0] k[4]);
 // CLK: clk=2,clk2=4
 always_ff @(posedge clk) if (a[0]) m <= x; else m[i] <= a;
 always_ff @(posedge clk) if (a[1]) begin k <= m; k[i][3:0] <= a[3:0]; k[i ^ 1] <= x[i]; end
 always_ff @(posedge clk2) y <= m[i] + k[3];
endmodule

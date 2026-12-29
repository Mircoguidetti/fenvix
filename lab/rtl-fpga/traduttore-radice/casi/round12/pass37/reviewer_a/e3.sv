module e3(input logic clk, input logic [3:0] we, input logic [1:0] k, input logic [2:0] i, j, input logic [3:0][7:0] a, output logic [7:0] o);
 logic [7:0] t [0:3][0:7];
 for (genvar g=0; g<4; g++) always_ff @(posedge clk) if (we[g]) t[g][i] <= a[g];
 assign o = t[k][j];
endmodule

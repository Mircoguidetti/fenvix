//C clk=2
module l10(input clk, input [5:0] i, input [3:0] d, output logic [23:0] v);
 for (genvar g = 0; g < 4; g++) always_ff @(posedge clk) if (i < 5) v[g*6 + i +: 2] <= d[g] ? 2'b11 : 2'b00;
endmodule

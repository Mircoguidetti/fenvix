//C clk=2
module l11(input clk, input [2:0] i, input [3:0] d, output logic [23:0] v);
 for (genvar g = 0; g < 4; g++) always_ff @(posedge clk) if (i <= 5) begin v[g*6 + i] <= d[g]; if (i != 0) v[g*6 + i - 1] <= ~d[g]; end
endmodule

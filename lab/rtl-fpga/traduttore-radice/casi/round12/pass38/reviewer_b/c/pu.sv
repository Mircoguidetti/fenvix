module pu(input clk, input v, input [1:0] lane, input [2:0] ra, input [7:0] d, output logic [7:0] o);
 // base of each group in a table, numbered from 1
 localparam int BASE [4:1] = '{12, 8, 4, 0}; // group 4 is outside of the memory of this variant
 logic [7:0] m [0:7];
 always_ff @(posedge clk) begin if (v) m[lane + BASE[3]] <= d; o <= m[ra]; end
endmodule

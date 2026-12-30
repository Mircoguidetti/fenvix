
module mF(input clk, input [1:0] en, we, input [2:0] a0, a1, input [7:0] d0, d1, input [2:0] ra, output [7:0] rd);
 logic [7:0] m [8]; wire [2:0] a [2] = '{a0, a1}; wire [7:0] d [2] = '{d0,d1};
 for (genvar p=0;p<2;p++) begin: g always_ff @(posedge clk) begin automatic logic [7:0] t = d[p]; if (en[p]) t = t + 1; if (we[p]) m[a[p]] <= t; end end
 assign rd = m[ra];
endmodule

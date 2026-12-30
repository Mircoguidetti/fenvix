module mB(input clk, input [1:0] we, input [2:0] wa0, wa1, input [31:0] wd0, wd1, input [2:0] ra, output [31:0] rd);
 logic [31:0] m [8]; wire [1:0][2:0] wa = {wa1, wa0}; wire [1:0][31:0] wd = {wd1, wd0};
 for (genvar p=0;p<2;p++) begin: g
  always_ff @(posedge clk) if (we[1-p]) m[wa[1-p]] <= wd[1-p];
 end
 assign rd = m[ra];
endmodule

module mG(input clk, input [2:0] we, input [2:0][2:0] wa, input [2:0][7:0] wd, input [2:0] ra, output [7:0] rd, output [2:0] v);
 logic [7:0] m [8]; logic [7:0] vld; 
 for (genvar p=0;p<3;p++) begin: g
  always_ff @(posedge clk) begin if (we[p]) begin m[wa[p]] <= wd[p]; vld[wa[p]] <= 1; end end
 end
 always_ff @(posedge clk) if (we == 0) vld[ra] <= 0;
 assign rd = m[ra]; assign v = {vld[ra], vld[1:0]};
endmodule

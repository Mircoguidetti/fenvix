// lr10-fnxir: la forma del banco dei registri di Rocket (rf_combMem.sv di Parendi): una scrittura, due letture.
module due_letture(input clk, input [4:0] ra, rb, wa, input we, input rea, reb, input [63:0] wd, output [63:0] qa, qb);
  reg [63:0] Memory[0:30];
  always @(posedge clk) begin if (we) Memory[wa] <= wd; end
  assign qa = rea ? Memory[ra] : 64'bx;
  assign qb = reb ? Memory[rb] : 64'bx;
endmodule

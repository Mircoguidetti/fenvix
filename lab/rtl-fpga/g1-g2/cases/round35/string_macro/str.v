`ifndef KIND_ARGS
`define KIND_ARGS .KIND("SLOW"), .W(8)
`endif
module cnt #(parameter KIND="SLOW", parameter W=8)(input clk, output reg [W-1:0] q);
initial q = 0; always @(posedge clk) q <= q + (KIND=="FAST" ? 4 : 1); endmodule
module str(input clk, output [7:0] q); cnt #(`KIND_ARGS) u(clk,q); endmodule

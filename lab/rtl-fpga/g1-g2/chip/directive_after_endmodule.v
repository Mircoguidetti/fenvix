// round 28 (external, LOW: unconnected_drive after endmodule on the same line)
// the chip leaves `unconnected_drive pull1 to the files after it, written on the endmodule line
module ud(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= q + d;
endmodule `unconnected_drive pull1

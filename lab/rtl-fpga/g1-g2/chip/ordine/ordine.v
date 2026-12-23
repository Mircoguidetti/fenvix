// Chip di prova della revisione da capo (revisore gstack): secondo file del chip, prova la macro di def.v. Con i file
// convertiti uno per uno il FNX-IR prendeva il ramo `else` (q 41), il chip il primo (q 42)
module oc(input clk, input [31:0] addr, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
`ifdef OR_VELOCE
  always @(posedge clk) q <= (addr == 32'h4000_0010) ? d + 8'h02 : d;
`else
  always @(posedge clk) q <= (addr == 32'h4000_0010) ? d + 8'h01 : d;
`endif
endmodule

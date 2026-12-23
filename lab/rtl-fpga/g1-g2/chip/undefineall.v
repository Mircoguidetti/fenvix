// Chip di prova del giro 24 (revisore esterno, MEDIO): `undefineall toglie le macro del chip ma non quelle del banco
// (+define+): VELOCE dopo `undefineall dipende dal banco e va controllata
`define VELOCE
`define PIU 8'd1
module ua(input clk, input [7:0] d, output reg [7:0] q);
  initial q = 8'h00;
`undefineall
`ifdef VELOCE
  always @(posedge clk) q <= d + 8'd2;
`else
  always @(posedge clk) q <= d + 8'd1;
`endif
endmodule

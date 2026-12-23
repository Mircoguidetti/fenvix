`begin_keywords "1364-2005"
// Chip di prova del giro 23 (revisore gstack, MEDIO): `begin_keywords in testa (forma della fase 1, Q2f-bis), con
// `logic` usato come nome; con il testo unico di Verilator si fermava sempre
module bk(input clk, input [7:0] d, output reg [7:0] q);
  reg [7:0] logic;
  initial q = 0;
  always @(posedge clk) begin logic = d + 8'd2; q <= logic; end
endmodule
`end_keywords

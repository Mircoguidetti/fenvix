// C1b: la tabella arriva da un parametro del modulo sopra e la memoria e' in sola lettura: il valore resta sbagliato per sempre
module rom #(parameter logic [7:0] INIT [4] = '{0, 0, 0, 0}) (input clk, input [1:0] k, output reg [7:0] o);
  reg [7:0] m [4];
  initial m = INIT;
  always @(posedge clk) o <= m[k];
endmodule
module tabp(input clk, input [1:0] k, output [7:0] o);
  rom #(.INIT('{8'h01, 8'h22, 8'h33, 8'hf4})) u (.*);
endmodule

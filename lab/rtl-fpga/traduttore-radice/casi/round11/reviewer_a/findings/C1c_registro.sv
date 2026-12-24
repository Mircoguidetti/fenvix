// C1c: lo stesso con un registro, l'indice e' una variabile
module tabr(input clk, input we, input [7:0] a, output reg [7:0] r);
  localparam logic [7:0] T [4] = '{8'h01, 8'h22, 8'h33, 8'hf4};
  integer i;
  initial begin r = 0; for (i = 0; i < 4; i = i + 1) r = r ^ T[i]; end
  always @(posedge clk) if (we) r <= a;
endmodule

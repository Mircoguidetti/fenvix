// a parte: clock invertito con un filo. Verilator normale e -O3 non vedono un fronte all'inizio; -O0 e con le variabili pubbliche si'. Il contatore resta avanti di 1 per sempre.
module inv(input clk, input [3:0] d, output reg [3:0] n);
  wire clk_n = ~clk;
  always @(posedge clk_n) n <= n + 1;
endmodule

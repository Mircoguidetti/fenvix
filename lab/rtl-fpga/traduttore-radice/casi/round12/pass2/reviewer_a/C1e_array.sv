module C1e_array(input clk, input s, input [7:0] a, input [7:0] b, input [1:0] i, output reg [7:0] y, output reg [7:0] t);
  // la stessa cosa di C1 con un array: un ramo scrive, l'altro legge, poi tutto si riscrive
  reg [7:0] m [0:3]; integer k;
  always @* begin y = a; if (s) m[1] = a; else y = m[1]; for (k = 0; k < 4; k = k + 1) m[k] = b + k; t = m[i]; end
endmodule

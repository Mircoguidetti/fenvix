// C1: una memoria caricata da una tabella costante. Verilator: 1 22 33 f4. Traduttore: 0 0 0 0, senza dirlo.
module tab(input clk, input we, input [1:0] k, input [7:0] a, output [7:0] o);
  localparam logic [7:0] T [4] = '{8'h01, 8'h22, 8'h33, 8'hf4};
  reg [7:0] m [4];
  integer i;
  initial for (i = 0; i < 4; i = i + 1) m[i] = T[i];
  always @(posedge clk) if (we) m[k] <= a;
  assign o = m[k];
endmodule

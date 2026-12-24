// M4: il banco, senza clock dati da fuori, prende rst_n per un clock di periodo fisso
module rstck(input clk, input rst_n, input d, output reg q);
  reg div; always @(posedge clk or negedge rst_n) if (!rst_n) div <= 0; else div <= ~div;
  always @(posedge div or negedge rst_n) if (!rst_n) q <= 0; else q <= d;
endmodule

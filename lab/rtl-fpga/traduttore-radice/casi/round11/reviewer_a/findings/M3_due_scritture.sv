// M3: due processi scrivono con <= lo stesso elemento di una memoria. Il banco dice "0 differenze" e non scrive che il risultato dipende dall'ordine;
// tutti i Verilator di un cliente (-O0, normale, -O3...) danno un altro valore quando rst e we sono alti insieme.
module due(input clk, input rst, input we, input [1:0] a, input [7:0] d, output [31:0] q);
  reg [7:0] m [0:3]; integer i;
  always @(posedge clk) if (we) m[a] <= d;
  always @(posedge clk) if (rst) for (i = 0; i < 4; i = i + 1) m[i] <= 0;
  assign q = {m[0], m[1], m[2], m[3]};
endmodule

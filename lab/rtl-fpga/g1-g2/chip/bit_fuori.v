// Chip di prova di G1 (revisori del giro 9): un bit di un vettore di 8 bit letto (`d[d[3:0]]`) e scritto (`r[d[7:4]]`)
// con un indice di 4 bit, che può uscire. Fuori misura Verilator taglia l'indice in lettura e non scrive, il FNX-IR fa
// un'altra cosa, e il convertitore non lo dice nel suo rapporto: genera.py si deve fermare e dirlo.
module bf(clk, d, q, r);
  input clk;
  input [7:0] d;
  output [7:0] q;
  output [7:0] r;
  reg [7:0] q = 8'h00;
  reg [7:0] r = 8'h00;
  always @(posedge clk) begin
    q <= {7'b0, d[d[3:0]]};
    r[d[7:4]] <= d[0];
  end
endmodule

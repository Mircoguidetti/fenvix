// Chip di prova di G1 (revisore esterno del giro 17): `unique case` con tutti e 4 i valori su 2 bit, senza `default`:
// l'asserzione non può fallire e genera.py non si deve fermare.
module ut (
  input  logic       clk,
  input  logic [1:0] s,
  input  logic [7:0] d,
  output logic [7:0] q
);
  logic [7:0] r = 8'h00;
  assign q = r;
  always_ff @(posedge clk) begin
    unique case (s)
      2'd0: r <= d;
      2'd1: r <= r + d;
      2'd2: r <= r ^ d;
      2'd3: r <= ~d;
    endcase
  end
endmodule

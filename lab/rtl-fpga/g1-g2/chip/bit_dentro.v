// Chip di prova di G1 (revisori del giro 9): bit e pezzi di un vettore scelti con un indice variabile che non può
// uscire (anche con un indice calcolato e un pezzo `+:`), letti e scritti: genera.py non si deve fermare, e il guscio
// deve dare la traccia del chip (banco/tb_bit.sv).
module bd(clk, d, q, r);
  input clk;
  input [7:0] d;
  output [7:0] q;
  output [15:0] r;
  reg [7:0] q = 8'h00;
  reg [15:0] r = 16'h0000;
  always @(posedge clk) begin
    r[d[2:0] * 4'd2 +: 2] <= d[7:6];
    if (d[5:4] == 2'd0) q <= {d[d[2:0]], r[d[3:0]], 6'b0};
    else if (d[5:4] == 2'd1) q <= r[d[7:5] +: 8];
    else q <= {4'h0, d[d[6:5] + 2'd1 +: 4]};
  end
endmodule

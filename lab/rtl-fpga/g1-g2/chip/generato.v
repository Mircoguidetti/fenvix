// Chip di prova di G1 (revisore gstack del giro 11): registri dentro un blocco generate con nome. La fase 1 non
// traduce i loro nomi (H5): il confronto a ingressi a caso si fa solo sulle uscite, e genera.py non si deve fermare.
module gn(clk, d, q);
  input clk;
  input [7:0] d;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  genvar i;
  for (i = 0; i < 2; i = i + 1) begin : g
    reg [3:0] r = 4'd0;
    always @(posedge clk) r <= d[i*4 +: 4] + 4'd1;
  end
  always @(posedge clk) q <= {g[1].r, g[0].r};
endmodule

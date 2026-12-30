// memoria con P porte, byte enable, scritta come nei libri: un processo per porta, un ciclo sui byte
module dp3b #(parameter int P = 2, D = 16, B = 4)(input logic clk, input logic [P-1:0] en, we, input logic [P-1:0][$clog2(D)-1:0] ad, input logic [P-1:0][B-1:0] be, input logic [P-1:0][B*8-1:0] wd, output logic [P-1:0][B*8-1:0] rd);
 logic [B*8-1:0] m [D];
 for (genvar p = 0; p < P; p++) begin : port
  always @(posedge clk) if (en[p]) begin
   for (int b = 0; b < B; b++) if (we[p] && be[p][b]) m[ad[p]][b*8 +: 8] <= wd[p][b*8 +: 8];
   rd[p] <= m[ad[p]];
  end
 end
endmodule

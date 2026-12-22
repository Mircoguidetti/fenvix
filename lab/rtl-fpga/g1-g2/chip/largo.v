// Chip di prova di G1-G2, scritto da noi: porte di 1, 7, 33, 64, 65, 128 e 200 bit (anche oltre 64 bit, piano r. 474),
// una memoria di 16 voci da 130 bit, un reset sincrono, uscite a registro e un'uscita combinatoria (`comb`, che dipende
// da un ingresso dello stesso ciclo: caso di G3, che G1 non riproduce e deve dichiarare).
module largo (
  input clk, input rst,
  input a1, input [6:0] a7, input [32:0] a33, input [63:0] a64, input [64:0] a65, input [127:0] a128,
  input [199:0] a200, input we, input [3:0] wa, input [3:0] ra,
  output reg q1, output reg [6:0] q7, output reg [32:0] q33, output reg [63:0] q64, output reg [64:0] q65,
  output reg [127:0] q128, output reg [199:0] q200, output reg [129:0] qm,
  output [64:0] comb
);
  reg [129:0] mem [0:15];
  always @(posedge clk) begin
    if (rst) begin
      q1 <= 1'b0; q7 <= 7'd5; q33 <= 33'h1_0000_0001; q64 <= 64'd0; q65 <= {1'b1, 64'd7}; q128 <= 128'd0;
      q200 <= 200'd0; qm <= 130'd0;
    end else begin
      q1 <= q1 ^ a1;
      q7 <= q7 + a7;
      q33 <= {q33[31:0], q33[32]} ^ a33;
      q64 <= q64 * 64'd3 + a64;
      q65 <= q65 + a65;
      q128 <= (q128 << 1) ^ a128;
      q200 <= q200 ^ a200 ^ (q200 >> 3);
      if (we) mem[wa] <= {a65, a65[63:0], a1} ^ {q65, q64, q1};
      qm <= mem[ra];
    end
  end
  assign comb = a65 ^ q65;
endmodule

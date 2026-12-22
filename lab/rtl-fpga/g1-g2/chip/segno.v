// Chip di prova di G1, scritto da noi (revisione gstack del giro 1, A1): porte `signed`. Il segno di una porta di
// uscita conta quando il banco la collega a un filo più largo (estensione con il segno del modulo, IEEE 1800 §23.3.3):
// il guscio deve dichiarare lo stesso segno. La porta `g` ha il nome che il guscio di prima usava per il suo chandle
// (revisore esterno del giro 1, M1). `k` è un'uscita costante (nel FNX-IR `out k %c` con %c `const`).
module segno (
  input clk, input rst,
  input signed [7:0] a, input signed [15:0] b, input [3:0] g,
  output reg signed [15:0] s, output reg signed [7:0] m, output reg [7:0] p, output reg neg,
  output signed [15:0] k
);
  always @(posedge clk) begin
    if (rst) begin
      s <= 16'sd0; m <= -8'sd3; p <= 8'd200; neg <= 1'b0;
    end else begin
      s <= s + a - (b >>> 3);
      m <= a - m;
      p <= p + {4'd0, g};
      neg <= s < 16'sd0;
    end
  end
  assign k = -16'sd16657;
endmodule

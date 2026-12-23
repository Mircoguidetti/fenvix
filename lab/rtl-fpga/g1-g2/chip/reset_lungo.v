// Chip di prova di G1 (revisore esterno del giro 13): come chip/reset_ni.v, ma il contatore deve arrivare a 300 fuori
// dal reset (un timer, un divisore di baud, un watchdog) prima del `(* full_case *)` che il convertitore traduce diverso
// dal simulatore. Con i reset rari in tutta la corsa il chip non restava mai fuori dal reset per 300 cicli di fila e
// il guscio diverso passava: ora i reset rari sono solo nel primo quarto, e genera.py si deve fermare nella corsa con
// i reset attivi bassi.
module rl(clk, rst_ni, d, q);
  input clk;
  input rst_ni;
  input [7:0] d;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  reg [8:0] c = 9'd0;
  reg [7:0] w;
  always @* begin
    w = 8'h00;
    (* parallel_case, full_case *)
    case (1'b1)
      d[0]: w = 8'h11;
      d[1]: w = 8'h22;
    endcase
  end
  always @(posedge clk) begin
    if (!rst_ni) begin c <= 9'd0; q <= 8'h00; end
    else begin
      if (c != 9'd300) c <= c + 9'd1;
      q <= (c == 9'd300) ? w : d;
    end
  end
endmodule

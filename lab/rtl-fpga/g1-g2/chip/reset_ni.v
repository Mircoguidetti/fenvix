// Chip di prova di G1 (revisori del giro 11): reset sincrono attivo basso chiamato `rst_ni` (stile lowRISC), un
// contatore che deve arrivare a 15 fuori dal reset, poi un `(* full_case *)` che il convertitore traduce diverso dal
// simulatore. Con tutti i bit a caso il chip esce dal reset per 15 cicli di fila quasi mai: il confronto lo deve
// prendere nella corsa con i reset attivi bassi (il verso non si indovina dal nome), e genera.py si deve fermare.
module rn(clk, rst_ni, d, q);
  input clk;
  input rst_ni;
  input [7:0] d;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  reg [3:0] c = 4'd0;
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
    if (!rst_ni) begin c <= 4'd0; q <= 8'h00; end
    else begin
      if (c != 4'd15) c <= c + 4'd1;
      q <= (c == 4'd15) ? w : d;
    end
  end
endmodule

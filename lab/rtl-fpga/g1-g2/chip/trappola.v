// Chip di prova di G1 (revisore gstack del giro 14; prova_semi.py e prova_vecchio.sh):
// processore in miniatura (come PicoRV32: un'istruzione non valida manda in trap fino al reset): dopo il reset
// aspetta 10 cicli, poi legge un'istruzione da d; se d[7:5] == 2 la esegue (q prende il mux full_case), se no trap.
// Il guasto è lo stesso di chip/reset_ni.v: (* full_case *) che CIRCT traduce diverso da Verilator quando d[1:0] == 0.
module tr(clk, rst_ni, d, q);
  input clk;
  input rst_ni;
  input [7:0] d;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  reg [3:0] c = 4'd0;
  reg [1:0] st = 2'd0;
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
    if (!rst_ni) begin c <= 4'd0; st <= 2'd0; q <= 8'h00; end
    else if (c != 4'd10) c <= c + 4'd1;
    else case (st)
      2'd0: st <= (d[7:5] == 3'd2) ? 2'd1 : 2'd2;
      2'd1: begin q <= w; st <= 2'd0; end
      default: st <= 2'd2;
    endcase
  end
endmodule

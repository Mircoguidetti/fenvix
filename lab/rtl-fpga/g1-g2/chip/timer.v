// Chip di prova di G1 (revisore esterno del giro 13; prova_semi.py e prova_vecchio.sh):
// prescaler: q si aggiorna una volta ogni 300 cicli fuori dal reset (come un divisore di baud o un timer)
module tm(clk, rst, d, q);
  input clk;
  input rst;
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
    if (rst) begin c <= 9'd0; q <= 8'h00; end
    else if (c == 9'd299) begin c <= 9'd0; q <= w; end
    else c <= c + 9'd1;
  end
endmodule

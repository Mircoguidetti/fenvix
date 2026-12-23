// Chip di prova di G1 (revisori del giro 12): come reset_ni.v, ma con il reset dei bus AXI `aresetn` (attivo basso,
// sincrono come negli IP AXI-Lite) e un secondo reset `sw_rst` attivo alto. Il confronto deve riconoscere tutti e due
// i nomi e provare le combinazioni dei versi: si deve fermare nella corsa "aresetn basso, sw_rst alto".
module ra(clk, aresetn, sw_rst, d, q);
  input clk;
  input aresetn;
  input sw_rst;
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
    if (!aresetn || sw_rst) begin c <= 4'd0; q <= 8'h00; end
    else begin
      if (c != 4'd15) c <= c + 4'd1;
      q <= (c == 4'd15) ? w : d;
    end
  end
endmodule

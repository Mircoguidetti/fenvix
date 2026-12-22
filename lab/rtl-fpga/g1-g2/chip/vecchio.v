// Chip di prova di G1, scritto da noi (revisori del giro 2): porte dichiarate alla vecchia maniera (Verilog-1995,
// `output [7:0] q; reg [7:0] q;`), intervalli crescenti e spostati (`[0:7]`, `[8:1]`) e un valore iniziale diverso da 0.
// Il guscio deve avere gli stessi intervalli (un bit letto con un nome gerarchico, `dut.r[0]`, deve essere lo stesso)
// e il valore iniziale già al tempo 0. La porta m ha il segno solo nella dichiarazione `reg signed` (revisore gstack del
// giro 3: nessuna prova aveva una porta alla vecchia maniera con segno).
module vecchio(clk, rst, d, q, r, s, m);
  input clk;
  input rst;
  input [7:0] d;
  output [7:0] q;
  reg [7:0] q = 8'h5a;
  output [0:7] r;
  reg [0:7] r = 8'h81;
  output reg [8:1] s;
  initial s = 8'h3c;
  output [7:0] m;
  reg signed [7:0] m = -8'sd3;
  always @(posedge clk) begin
    if (rst) begin
      q <= 8'd0; r <= 8'd1; s <= 8'd2; m <= 8'sd1;
    end else begin
      q <= q + d;
      r <= {r[1:7], ^d};
      s <= s ^ d;
      m <= m - 8'sd7;
    end
  end
endmodule

// Chip di prova di G1, scritto da noi (revisori del giro 2): porte dichiarate alla vecchia maniera (Verilog-1995,
// `output [7:0] q; reg [7:0] q;`), intervalli crescenti e spostati (`[0:7]`, `[8:1]`) e un valore iniziale diverso da 0.
// Il guscio deve avere gli stessi intervalli (un bit letto con un nome gerarchico, `dut.r[0]`, deve essere lo stesso)
// e il valore iniziale già al tempo 0.
module vecchio(clk, rst, d, q, r, s);
  input clk;
  input rst;
  input [7:0] d;
  output [7:0] q;
  reg [7:0] q = 8'h5a;
  output [0:7] r;
  reg [0:7] r = 8'h81;
  output reg [8:1] s;
  initial s = 8'h3c;
  always @(posedge clk) begin
    if (rst) begin
      q <= 8'd0; r <= 8'd1; s <= 8'd2;
    end else begin
      q <= q + d;
      r <= {r[1:7], ^d};
      s <= s ^ d;
    end
  end
endmodule

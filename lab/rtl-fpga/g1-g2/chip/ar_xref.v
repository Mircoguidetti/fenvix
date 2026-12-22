// Chip di prova di G1 (revisore gstack del giro 8): come ar.v, ma i due fronti sono scritti con nomi gerarchici
// (`ar.clk`, `ar.rst`). genera.py si deve fermare con il messaggio "più di un fronte".
module ar(clk, rst, q);
  input clk, rst;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  reg [7:0] cnt = 8'h00;
  always @(posedge ar.clk or posedge ar.rst)
    if (rst) cnt <= 8'h10;
    else cnt <= cnt + 8'd1;
  always @(posedge clk) q <= cnt;
endmodule

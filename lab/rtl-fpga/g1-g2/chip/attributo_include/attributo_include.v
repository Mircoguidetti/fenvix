// Chip di prova di G1 (revisore gstack del giro 16): il `(* full_case *)` arriva solo dall'include corpo.vh:
// G1 non lo sa togliere e genera.py si deve fermare con un messaggio.
module rb(clk, rst, we, addr, wdata, q);
  input clk, rst, we;
  input [31:0] addr;
  input [7:0] wdata;
  output [7:0] q;
  reg [7:0] q = 8'h00;
  reg [7:0] w;
`include "corpo.vh"
  always @(posedge clk)
    if (rst) q <= 8'h00;
    else if (we && addr == 32'h4000_0010) q <= w;
endmodule

//C clk=2
module k2(input clk, input [3:0] a, b, input [1:0] u, input p, q, output logic [3:0] z);
  function automatic logic [3:0] f(input logic [3:0] a, b, input logic [1:0] u, input logic p, q);
    logic [3:0] y; y = a; if (u != 2) begin if (u != 2) y = b; else return 4'd9; end return y;
  endfunction
  assign z = f(a, b, u, p, q);
endmodule

module oob1(input [32:0] e, input [2:0] i, output [7:0] h);
  function automatic logic [7:0] f(input logic [7:0] x, input logic [2:0] j); f = {6'd0, x[j +: 2]}; endfunction
  assign h = f(e, i);
endmodule

module e2(input clk, input [3:0] a, output logic [7:0] y);
  function automatic [3:0] f(input [3:0] p, k); f = {p[3:2], p[1:0]} / (p ^ k); endfunction
  assign y = {f(a, 4'd0), f(a, 4'd1)};
endmodule

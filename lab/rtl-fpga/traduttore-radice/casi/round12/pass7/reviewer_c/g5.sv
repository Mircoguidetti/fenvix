module g5(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] g;
  function automatic logic [7:0] hit(input [7:0] x); g = g + 1; hit = x ^ g; endfunction
  always_comb begin g = a; case (1'b1) hit(b) > 100: y = g; hit(a) > 50: y = ~g; default: y = 3; endcase z = g; end
endmodule

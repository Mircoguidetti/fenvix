module c5(input clk, input [3:0] d, output logic [3:0] o, output logic [3:0] t);
  function [3:0] f(input [3:0] x); f = x + y; endfunction
  wire [3:0] y = t + 4'd1;
  always @(posedge clk) begin t = d; o <= f(d); end
endmodule

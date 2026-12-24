module h7(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] g;
  function automatic [7:0] f(input [7:0] x); g = g + x; f = g ^ 8'h55; endfunction
  always_ff @(posedge clk) begin y <= g + f(a); z <= g - f(g); end
endmodule

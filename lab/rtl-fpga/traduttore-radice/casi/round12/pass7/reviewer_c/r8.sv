module r8(input clk, input [7:0] a, output logic [7:0] y);
  function automatic logic inv(input x); inv = ~x; endfunction
  always_ff @(posedge inv(clk)) y <= a;
endmodule

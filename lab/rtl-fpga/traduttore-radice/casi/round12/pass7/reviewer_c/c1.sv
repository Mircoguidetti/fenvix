module c1(input clk, input [7:0] a, input b, output logic [7:0] y, output logic [7:0] r);
  function automatic [7:0] f(input [7:0] x); /*verilator no_inline_task*/ logic [7:0] m[2]; m[0] = x; m[1] = ~x; f = m[x[0]]; endfunction
  always_ff @(posedge clk) begin r = a; if (b) r <= ~a; y <= f(a); end
endmodule

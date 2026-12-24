module y1(input [7:0] a, output logic [7:0] y);
  function automatic [7:0] f(input [7:0] x); /* verilator no_inline_task */
    logic [7:0] t; t[3:0] = x[7:4]; f = t ^ x; t[7:4] = x[3:0]; f = f + t;
  endfunction
  always_comb y = f(a);
endmodule

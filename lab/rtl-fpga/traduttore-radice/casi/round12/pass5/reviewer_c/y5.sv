module y5(input [7:0] a, output logic [7:0] y);
  function automatic [7:0] f(input [7:0] x); /* verilator no_inline_task */
    logic [7:0] t; t[3:0] = x[7:4]; return t;
  endfunction
  always_comb y = f(a);
endmodule

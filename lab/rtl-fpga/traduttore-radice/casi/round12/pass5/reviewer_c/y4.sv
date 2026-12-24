module y4(input clk, input [7:0] a, output logic [7:0] y);
  function automatic [7:0] f(input [7:0] x); /* verilator no_inline_task */
    logic [7:0] t; if (x[0]) t[3:0] = x[7:4]; else t = x; f = {t[3:0], x[3:0]};
  endfunction
  always_ff @(posedge clk) y <= f(a);
endmodule

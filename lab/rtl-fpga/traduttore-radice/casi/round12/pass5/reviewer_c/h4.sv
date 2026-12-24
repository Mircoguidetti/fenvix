module h4(input [2:0] a, output logic [7:0] o);
  localparam logic [7:0] K = 8'd9;
  function automatic [7:0] f(input [2:0] x); /* verilator no_inline_task */ f = 0; for (int i = 0; i < 8; i++) if (x == i[2:0]) f = K + i[7:0]; endfunction
  assign o = f(a);
endmodule

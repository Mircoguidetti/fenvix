module h1(input clk, input [2:0] a, output logic [7:0] o);
  localparam logic [7:0] T [0:7] = '{8'd3,8'd7,8'd1,8'd9,8'd200,8'd11,8'd5,8'd77};
  function automatic [7:0] f(input [2:0] x); /* verilator no_inline_task */ f = T[x] + 1; endfunction
  always_comb o = f(a);
endmodule

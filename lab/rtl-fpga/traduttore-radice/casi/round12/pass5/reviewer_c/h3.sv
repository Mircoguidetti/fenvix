module h3(input [2:0] a, output logic [7:0] o);
  localparam logic [7:0] T [0:7] = '{8'd3,8'd7,8'd1,8'd9,8'd200,8'd11,8'd5,8'd77};
  function automatic [7:0] f(input [2:0] x, input int n); if (n == 0) f = 8'd1; else f = f(x + 1, n - 1) + T[x]; endfunction
  assign o = f(a, 3);
endmodule

module h2(input [3:0] a, output logic [7:0] o);
  localparam logic [7:0] T [0:7] = '{8'd3,8'd7,8'd1,8'd9,8'd200,8'd11,8'd5,8'd77};
  function automatic [7:0] f(input [3:0] x); if (x == 0) f = 8'd1; else f = f(x - 1) + T[x[2:0]]; endfunction
  assign o = f(a);
endmodule

module r1(input clk, input [2:0] a, output logic [1:0] y);
  task automatic tk(input p, x, output logic o); logic u; if (x) u = p; o = x & u; endtask
  assign y[0] = a[0];
  always_comb tk(y[0], a[1], y[1]);
endmodule

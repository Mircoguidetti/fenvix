module c_fn_ar(input clk, input [7:0] a, output logic [7:0] y);
  localparam logic [3:0] X = 4'b10x0;
  function automatic logic f(input logic [3:0] q); return q[1]; endfunction
  function automatic logic [7:0] h(input int u); if (f(X)) return 8'd5; else return 8'd9; endfunction
  localparam logic [7:0] Q = h(1);
  always @(posedge clk) y <= a + Q;
endmodule

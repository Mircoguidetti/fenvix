module c_lp_as(input clk, input [7:0] a, output logic [7:0] y);
  function automatic logic g(input int k); logic [2:0] v; v = 3'b101; return v[k]; endfunction
  localparam logic [7:0] Q = (g(3)) ? 8'd5 : 8'd9;
  always @(posedge clk) y <= a + Q;
endmodule

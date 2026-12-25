module v1(input clk, input [69:0] a, b, input [6:0] s, input e, output logic [139:0] r, output logic [69:0] t, output logic [7:0] c, output logic x);
  // a sum of 70 bits put aside in a local vector and then repeated, selected, counted
  logic [69:0] m;
  always_comb begin
    m = a; if (e) begin m = a + b; m[3] = b[0]; end
    r = {2{m}}; t = m >>> s; c = $countones(m) + 8'(m[69:64]); x = ^m;
  end
endmodule

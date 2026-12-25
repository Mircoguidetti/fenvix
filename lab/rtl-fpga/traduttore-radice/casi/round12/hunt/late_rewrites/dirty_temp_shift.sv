module dirty_temp_shift(input clk, input [4:0] a, b, input [2:0] s, output logic [4:0] q, output logic z);
  always_comb begin automatic logic [4:0] t = a << s; automatic logic [4:0] u = ~b; q = t >> 1; z = (t[4] & u[4]) | (t[3] & u[3]) | (t[2] & u[2]); end
endmodule

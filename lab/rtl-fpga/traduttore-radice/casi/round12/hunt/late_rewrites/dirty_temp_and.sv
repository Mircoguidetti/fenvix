module dirty_temp_and(input clk, input [4:0] a, b, output logic [3:0] q);
  always_comb begin automatic logic [4:0] t = a + b;
    q[0] = t[0] & t[1] & t[2] & t[3] & t[4]; q[1] = t[0] | t[1] | t[2] | t[3] | t[4];
    q[2] = t[4] ^ t[3] ^ t[2] ^ t[1] ^ t[0]; q[3] = ~t[4] & ~t[3] & ~t[2]; end
endmodule

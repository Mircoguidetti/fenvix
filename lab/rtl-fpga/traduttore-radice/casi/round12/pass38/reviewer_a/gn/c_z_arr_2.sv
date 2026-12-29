module c_z_arr_2(input clk, input [1:0] a, b, input [1:0] i, input [2:0] s, output [19:0] o);
  logic [1:0] t [0:2], u [0:2], v [0:2]; logic [1:0] k;
  always_comb begin k = 0; t = v; t = '{a^b,a,b}; u = '{a^b,~a,a^b}; v = '{a^b,~a,b}; u[0][0] = b[1]; v = t; if (s[1]) begin t[2] = k; k = u[0]; end end
  assign o = {k,v[2],v[1],v[0],u[2],u[1],u[0],t[2],t[1],t[0]};
endmodule

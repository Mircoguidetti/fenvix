module f_arr_ret(input clk, input [7:0] d, input [1:0] i, output logic [7:0] o);
  typedef logic [7:0] a4 [0:3]; function automatic a4 mk(input [7:0] x); for (int k = 0; k < 4; k++) mk[k] = x << k; endfunction
  a4 r; always_ff @(posedge clk) r <= mk(d); assign o = r[i];
endmodule

module a_table_func(input clk, input [3:0] i, output [7:0] a);
  typedef logic [7:0] t [0:15]; function automatic t mk(); for (int k = 0; k < 16; k++) mk[k] = 8'(k * k + 3); endfunction
  localparam t T = mk(); assign a = T[i];
endmodule

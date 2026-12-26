package pk; parameter N = 3; typedef logic [N-1:0][3:0] arr_t; function automatic arr_t rot(arr_t x, int k); arr_t r; foreach (r[i]) r[i] = x[(i + k) % N]; return r; endfunction endpackage
module v5 import pk::*; (input clk, input [11:0] a, input [1:0] k, output arr_t y, output logic [3:0] s);
  arr_t t; always_comb t = rot(arr_t'(a), int'(k)); always_ff @(posedge clk) begin y <= rot(y ^ t, 1); s <= y[k % 3] + t.size() ; end
endmodule

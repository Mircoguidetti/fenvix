module f_side_cond(input clk, input a, b, input [3:0] d, output logic [3:0] n, output logic [3:0] o);
  function automatic logic [3:0] bump(input logic [3:0] v); n = n + v; return n; endfunction
  always_ff @(posedge clk) o <= a ? bump(d) : b ? bump(4'd1) + bump(4'd2) : 4'd0;
endmodule

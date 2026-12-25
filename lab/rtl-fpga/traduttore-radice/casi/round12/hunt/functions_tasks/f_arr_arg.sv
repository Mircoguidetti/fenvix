module f_arr_arg(input clk, input [1:0] i, input [7:0] d, output logic [7:0] o);
  logic [7:0] m [0:3]; typedef logic [7:0] a4 [0:3];
  function automatic [7:0] sm(input a4 x); sm = 0; for (int k = 0; k < 4; k++) sm += x[k]; endfunction
  always_ff @(posedge clk) begin m[i] <= d; o <= sm(m); end
endmodule

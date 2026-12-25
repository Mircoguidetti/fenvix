module sn_two_blocks_call(input logic clk, input logic [7:0] a, input logic s, output logic [7:0] y);
  logic [7:0] x [0:3];
  function automatic [7:0] inc(input [7:0] v); /*verilator no_inline_task*/ return v + 1; endfunction
  always_comb begin x[0] = a; x[2] = inc(x[1]); end
  always_comb begin x[1] = inc(x[0]); x[3] = inc(x[2]); end
  assign y = x[3];
endmodule

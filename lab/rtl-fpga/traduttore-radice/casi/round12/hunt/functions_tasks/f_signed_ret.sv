module f_signed_ret(input clk, input [7:0] a, output [15:0] o, output lt);
  function automatic signed [7:0] s(input [7:0] x); return x; endfunction
  assign o = s(a) + 16'sd0; assign lt = s(a) < 0;
endmodule

module ni1(input clk, input a, b, input [3:0] d, output logic [3:0] q, output w);
  wire v = a, r = b;
  function automatic logic fire(); /*verilator no_inline_task*/ return v && r; endfunction
  wire f = fire(); assign w = f;
  always_ff @(posedge clk) if (f) q <= d;
endmodule
module sub(input a, b, output o); /*verilator no_inline_module*/ wire v = a, r = b;
  function automatic logic fire(); /*verilator no_inline_task*/ return v && r; endfunction
  assign o = fire(); endmodule
module ni2(input clk, input a, b, output w); sub s(a,b,w); endmodule
interface nif; logic val, rdy; function automatic logic fire(); /*verilator no_inline_task*/ return val && rdy; endfunction 
 wire g = fire(); endinterface
module ni3(input clk, input a, b, output w); nif x(); assign x.val = a; assign x.rdy = b; assign w = x.g; endmodule

interface f5_noinline_if; logic val, rdy; function automatic logic fire(); /*verilator no_inline_task*/ return val && rdy; endfunction endinterface
module f5_noinline(input clk, input a, b, input [3:0] d, output logic [3:0] q, output w);
  f5_noinline_if x(); assign x.val = a; assign x.rdy = b;
  wire f = x.fire(); assign w = f;
  always_ff @(posedge clk) if (f) q <= d;
endmodule

module void_call(input clk, input [7:0] d, output reg [7:0] y, output [7:0] z);
  function automatic [7:0] f(input [7:0] a); /* verilator no_inline_task */ return a + 1; endfunction
  function automatic [7:0] g(input [7:0] a, output [7:0] b); /* verilator no_inline_task */ b = a ^ 3; return a - 1; endfunction
  reg [7:0] n; assign z = n; always @(posedge clk) begin void'(f(d)); void'(g(d, n)); y <= n ^ f(d); end
endmodule

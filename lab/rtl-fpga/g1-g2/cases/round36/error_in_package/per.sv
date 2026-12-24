package chk;
  function automatic void expect_eq(int a, int b);
    if (a != b) $error("mismatch %0d %0d", a, b);
  endfunction
endpackage
module c(input wire clk, input wire [7:0] d, output reg [7:0] q);
  always @(posedge clk) q <= d + 8'd1;
endmodule

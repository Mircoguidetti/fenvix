module g2(input clk, input [4:0] b, input [1:0] n, output reg [7:0] y);
  function automatic [4:0] f(input [4:0] b, input [1:0] n); integer i;
    if (n == 0) begin for (i = 0; i < 5; i = i + 1) f[i] = b[4-i]; end else f = f({b[3:0], b[4]}, n - 2'd1);
  endfunction
  always @(posedge clk) y <= {3'd0, f(b, n)};
endmodule

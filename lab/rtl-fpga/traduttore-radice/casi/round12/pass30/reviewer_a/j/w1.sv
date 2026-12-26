module w1(input clk, input [31:0] a, input [4:0] b, output reg [7:0] o);
  function [4:0] f(input [4:0] b); integer i; for (i = 0; i < 5; i = i + 1) f[i] = b[4-i]; endfunction
  reg [7:0] r1, r2, r3; reg hit;
  always @(posedge clk) begin
    r1 <= {3'd0, f(b)}; r3 <= {3'd0, f(b)} + a[7:0]; r2 <= r1 * 3 + a[15:8]; hit <= a == 32'hDEADBEEF;
    o <= hit ? r2 ^ r3 : {4'd0, a[3:0]};
  end
endmodule

module t(input clk, input [7:0] d, output [3:0] a, b, output logic [7:0] q);
  assign {a, b} = 8'h5a; logic [3:0] m; logic [3:0] n [0:1]; initial m = 3; initial begin n[0] = 1; n[1] = 2; end
  function automatic [7:0] f(input [7:0] x); return x ^ 8'h3; endfunction
  wire [7:0] k; assign k = f(8'h11); always_ff @(posedge clk) begin q <= k + m + n[d[0]]; m <= m + 1; n[d[1]] <= d[3:0]; end
endmodule

// the output of a recursive task, read after the call of itself
module t(input clk, input [127:0] a, output logic [127:0] y);
  task automatic f(input logic [1:0] n, input logic [127:0] x, output logic [127:0] p);
    logic [127:0] q;
    p = x + 128'(n);
    if (n != 0) begin f(n - 2'd1, x ^ 128'h5a, q); p = p + (q ^ 128'h33); end
  endtask
  always_ff @(posedge clk) begin logic [127:0] w; f(3, a, w); y <= w; end
endmodule

// the output of a recursive task, read after the call of itself
module t(input clk, input [7:0] a, output logic [7:0] y);
  task automatic f(input logic [1:0] n, input logic [7:0] x, output logic [7:0] p);
    logic [7:0] q;
    p = x + 8'(n);
    if (n != 0) begin f(n - 2'd1, x ^ 8'h5a, q); p = p + (q ^ 8'h33); end
  endtask
  always_ff @(posedge clk) begin logic [7:0] w; f(3, a, w); y <= w; end
endmodule

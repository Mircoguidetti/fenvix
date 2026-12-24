// two outputs
module t(input clk, input [7:0] a, output logic [7:0] y, z);
  task automatic f(input logic [1:0] n, input logic [7:0] x, output logic [7:0] p, output logic [7:0] r);
    logic [7:0] q, s;
    p = x + 8'(n); r = x ^ 8'h0f;
    if (n != 0) begin f(n - 2'd1, x ^ 8'h5a, q, s); p = p + (q ^ s); r = r - q; end
  endtask
  always_ff @(posedge clk) begin logic [7:0] w, v; f(3, a, w, v); y <= w; z <= v; end
endmodule

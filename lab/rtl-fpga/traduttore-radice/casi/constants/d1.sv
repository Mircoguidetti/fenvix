module d1(input clk, input [7:0] b, input [7:0] c, input [3:0] n, output reg [7:0] y0, y1, y2, y3, y4, y5, y6, y7, y8);
  function automatic [7:0] f(input [7:0] x, input [7:0] z); f = x / z; endfunction
  wire [7:0] w = b;
  reg [7:0] t, u, r1, r2;
  always_comb begin t = b; u = t / b; end
  always @(posedge clk) begin
    r1 <= b; r2 <= b;
    y0 <= f(b, b);
    y1 <= w / b;
    y2 <= u;
    y3 <= r1 / r2;
    y4 <= (b & 8'h0) / (b & 8'h0);
    y5 <= {4'd0, n} / {4'd0, n};
    y6 <= b[7:0] / b;
    begin automatic logic [7:0] q = b; y7 <= q / b; end
    y8 <= (b / c) + 1;
  end
endmodule

// Round 31: instance arrays [0:N] and [N:0], generate loops up, down and with a step, with a genvar of their own or
// not, in a module and in its sub-module: a bench bind makes the same instances in the same order.
module tro_leaf(input logic clk, input logic a, output logic y);
  initial y = 1'b0;
  always @(posedge clk) y <= a;
endmodule
module tro_mid(input logic clk, input logic a);
  tro_leaf up [0:2] (.clk(clk), .a(a), .y());
  for (genvar i = 2; i >= 0; i = i - 1) begin : down
    tro_leaf l [1:0] (.clk(clk), .a(a), .y());
  end
endmodule
module tro(input logic clk, input logic [7:0] d, output logic [7:0] q);
  genvar i;
  for (i = 0; i < 6; i = i + 2) begin : step
    tro_leaf l(.clk(clk), .a(d[i]), .y());
  end
  for (genvar k = 7; k >= 0; k -= 3) begin : step_down
    if (1) begin : in
      tro_mid m(.clk(clk), .a(d[k]));
    end
  end
  tro_leaf one [3:3] (.clk(clk), .a(d[0]), .y());
  tro_leaf neg [-1:1] (.clk(clk), .a(d[0]), .y());
  initial q = 8'd0;
  always @(posedge clk) q <= d;
endmodule

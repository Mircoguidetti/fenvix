module m(input clk, input en, output logic [3:0] q = 4'd9);
  always_ff @(posedge clk) if (en) q <= q + 1;
endmodule
module t(input clk, input en, output [3:0] y, output [3:0] z, output logic [3:0] x);
  logic [3:0] p; m u(.clk(clk), .en(en), .q(p)); assign y = p; m v(clk, en, z);
  initial x = 3; always_ff @(posedge clk) x <= p ^ z ^ x;
endmodule

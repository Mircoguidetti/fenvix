interface lif; logic en, le; logic [7:0] d; endinterface
module lat(lif i, input ck, output logic [7:0] q); always_latch if (!ck) if (i.en) q = i.d; endmodule
module t(input clk, rst, input en, input [7:0] d, output logic [7:0] q, output logic [23:0] n, output logic tick);
  lif i(); assign i.en = en; assign i.d = d; lat u(i, clk, q); always_ff @(posedge clk) if (rst | tick) n <= 0; else n <= n + q; assign tick = n >= 24'd1234567;
endmodule

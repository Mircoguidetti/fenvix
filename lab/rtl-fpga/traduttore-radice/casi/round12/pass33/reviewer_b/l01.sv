interface lif(input logic ck); logic en; logic [7:0] d, q; always_latch if (!ck) if (en) q = d; modport m(output en, d, input q); endinterface
module t(input clk, input en, input [7:0] d, output logic [15:0] n, output logic hit); lif i(clk); assign i.en = en; assign i.d = d; always_ff @(posedge clk) n <= n + i.q; assign hit = n == 16'h1234; endmodule

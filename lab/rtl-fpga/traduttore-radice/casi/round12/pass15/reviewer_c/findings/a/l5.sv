module t(input clk, input en, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
logic l = 1; always_latch if (en) l = a[0];
wire r = ~l; always_ff @(posedge clk or negedge r) if (!r) o <= 5; else o <= a; assign o2 = 0;
endmodule

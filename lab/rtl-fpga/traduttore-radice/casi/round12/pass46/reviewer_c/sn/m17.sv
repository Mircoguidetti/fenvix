module m17(input clk, rst_n, input [7:0] x, output logic [7:0] y); // macro style with 'dx and assertions on x
logic [7:0] q; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= 8'd0; else if (x[0]) q <= x; else if (!x[0]) q <= q; else q <= 'x; assign y = q; as: assert property (@(posedge clk) disable iff (!rst_n) !$isunknown(y)); endmodule

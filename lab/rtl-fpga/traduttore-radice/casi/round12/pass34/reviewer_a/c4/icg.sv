module icg(input clk, en, te, output g); logic l; always_latch if (!clk) l = en | te; assign g = clk & l; endmodule
module t(input clk, rst, input en, input [3:0] d, output logic [3:0] q, c); wire g; icg i(.clk, .en(en & ~c[3]), .te(1'b0), .g); always_ff @(posedge g or posedge rst) if (rst) q <= 0; else q <= d + c; always_ff @(posedge clk) if (rst) c <= 0; else c <= c + q; endmodule

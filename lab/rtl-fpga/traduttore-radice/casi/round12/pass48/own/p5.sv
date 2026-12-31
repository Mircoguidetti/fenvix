module K2(input ck, input an, output rn); logic [1:0] s; always_ff @(posedge ck or negedge an) if (!an) s <= '0; else s <= {s[0], 1'b1}; assign rn = s[1]; endmodule
module In3(input logic kk, input logic ee = 1'b1, output logic [7:0] q); always_ff @(posedge kk) if (ee) q <= q + 1; endmodule
module p5(input clk, input rst_n, en, input [7:0] a, output [7:0] o, output [7:0] w);
wire k2; K2 k2_i(.ck(clk), .an(rst_n), .rn(k2)); In3 u(.kk(clk), .ee(k2), .q(w));
wire g2 = k2; wire go; assign go = g2 | en; logic [7:0] q3; always_ff @(posedge clk or negedge go) if (!go) q3 <= 8'd76; else q3 <= a;
assign o = q3;
endmodule

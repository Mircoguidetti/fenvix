
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [15:0] acc; always_ff @(posedge clk) acc <= c ? 0 : acc + s * q; logic [15:0] z; always_ff @(posedge clk) if (c) z <= 0; else z <= z + {{8{s[7]}}, s} * {{8{q[7]}}, q}; assign o = acc; assign e = z;
endmodule

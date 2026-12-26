
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] st; always_ff @(posedge clk) st <= st == 0 ? 8'hff : st - 1; logic [7:0] z; always_ff @(posedge clk) z <= z - 1; assign o = st; assign e = z;
endmodule

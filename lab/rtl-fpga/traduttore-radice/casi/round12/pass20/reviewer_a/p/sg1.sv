interface I1; logic [7:0] r; task n(input [7:0] v); reg [7:0] s; s = s + v; r <= s; endtask endinterface
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [7:0] x; assign o = x; I1 i(); always_ff @(posedge clk) i.n(a); assign x = i.r; logic [7:0] y = 0; always_ff @(posedge clk) y <= y + a; assign e = y;
endmodule

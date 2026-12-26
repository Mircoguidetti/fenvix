module o9(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
struct {logic [7:0] x; logic y;} u; always_ff @(posedge clk) begin u.x <= a; u.y <= b[0]; end assign q = u.x; assign r = u.y; assign s = 0;
endmodule

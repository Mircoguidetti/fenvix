interface inn; logic [3:0] x; endinterface
interface outr; inn a(); inn b(); logic s; wire [3:0] m = s ? a.x : b.x; endinterface
module if_nested(input clk, input s, input [3:0] p, q, output logic [3:0] o); outr u(); assign u.a.x = p; assign u.b.x = q; assign u.s = s; always_ff @(posedge clk) o <= u.m + o; endmodule

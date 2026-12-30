module s1(input clk, input en, input f, input [7:0] a, output logic [7:0] o, output [7:0] y);
logic d0 = 0; always @(posedge en) d0 = 1;
logic [1:0] n2; logic z2; always @(posedge d0) begin n2 = n2 + 0; z2 <= n2[1]; end
logic [7:0] q; always @(posedge clk) q <= a;
assign o = q; assign y = {q[6:0], z2};
endmodule
module s2(input clk, input en, input f, input [7:0] a, output logic [7:0] o, output [7:0] y);
logic [1:0] n2; logic z2; always @(posedge en) begin n2 = n2 + 0; z2 <= n2[1]; end
logic [7:0] q; always @(posedge clk) q <= a;
assign o = q; assign y = {q[6:0], z2};
endmodule

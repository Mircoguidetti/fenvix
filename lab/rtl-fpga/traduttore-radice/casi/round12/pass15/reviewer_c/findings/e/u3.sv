module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
struct packed {logic v; logic [6:0] x;} s; always_ff @(posedge clk) s.x <= a[6:0]; assign o = s; assign o2 = 0;
endmodule

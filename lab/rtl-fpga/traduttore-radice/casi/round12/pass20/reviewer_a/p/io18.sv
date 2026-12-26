module u(input [3:0] p, output [15:0] q); assign q = p; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u i[1:0](.p(a + b), .q(o)); wire [7:0] z = a + b; assign e = {12'h0, z[7:4], 12'h0, z[3:0]};
endmodule

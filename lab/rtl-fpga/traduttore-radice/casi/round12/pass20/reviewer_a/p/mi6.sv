interface I; logic [7:0] x; endinterface module u(I i, output [7:0] y); assign y = i.x; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
I i[0:2](); for (genvar k = 0; k < 3; k++) assign i[k].x = a + k; u n[2:0](.i(i), .y(o[23:0])); assign o[31:24] = 0; assign e = {a, 8'(a + 1), 8'(a + 2)};
endmodule

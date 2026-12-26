module u(inout [7:0] p, input en, input [7:0] d, output [7:0] r); assign p = en ? d : 8'hzz; assign r = p; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [7:0] bus; u u1(bus, c, a, o[7:0]); u u2(bus, !c, b, o[15:8]); assign o[31:16] = 0; assign e = c ? {a, a} : {b, b};
endmodule

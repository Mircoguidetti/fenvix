module t(input clk, rst_n, en, we, input [3:0] a, b, input [7:0] d, e, output logic [7:0] q, r);
 wire [7:0] p; pad u(.io(p), .o(d), .oe(en), .i(q)); assign p = en ? 8'bz : e; assign r = p; endmodule module pad(inout [7:0] io, input [7:0] o, input oe, output [7:0] i); assign io = oe ? o : 8'bz; assign i = io;
endmodule

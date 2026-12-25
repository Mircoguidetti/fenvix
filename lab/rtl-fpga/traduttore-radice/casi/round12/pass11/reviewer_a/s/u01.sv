module u01u(inout wire [7:0] bus, input oe, input [7:0] d, output [7:0] q); assign bus = oe ? d : 8'hzz; assign q = bus; endmodule
module u01(input clk, input [1:0] sel, input [7:0] a, b, output logic [7:0] y, output [7:0] z);
 wire [7:0] bus; u01u p(.bus(bus), .oe(sel == 0), .d(a), .q()), q(.bus(bus), .oe(sel == 1), .d(b), .q(z)); u01u r(.bus(bus), .oe(sel[1]), .d(8'h3c), .q()); always_ff @(posedge clk) y <= bus;
endmodule

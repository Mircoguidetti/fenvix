// internal tri-state bus, inout between modules, wired
module p02d(input logic oe, input logic [7:0] d, inout wire [7:0] b, output logic [7:0] i); assign b = oe ? d : 8'hzz; assign i = b; endmodule
module p02(input logic clk, input logic [1:0] s, input logic [7:0] x, y, z, output logic [7:0] a, b, c, q); wire [7:0] bus; p02d u0(s==0, x, bus, a); p02d u1(s==1, y, bus, b); p02d u2(s>=2, z, bus, c); always_ff @(posedge clk) q <= bus; endmodule

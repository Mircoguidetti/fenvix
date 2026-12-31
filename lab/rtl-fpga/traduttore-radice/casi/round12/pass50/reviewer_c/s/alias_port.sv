module ap (inout wire [15:0] b, input oe, input [15:0] d, output [15:0] q); assign b = oe ? d : 'z; assign q = b; endmodule
module alias_port (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
wire [15:0] bus; logic [15:0] q0, q1; ap u0 (bus, v, d, q0); ap u1 (bus, !v, e, q1); assign y = q0 ^ {q1[7:0], 8'h0};
endmodule

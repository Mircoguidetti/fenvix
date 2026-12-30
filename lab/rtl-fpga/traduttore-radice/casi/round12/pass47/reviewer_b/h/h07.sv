module h07(inout wire [3:0] pad, input logic oe, input logic [3:0] o, output logic [3:0] i); assign pad = oe ? o : 'z; assign i = pad; endmodule

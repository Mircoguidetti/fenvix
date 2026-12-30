module k10(input clk, inout wire [7:0] pad, input oe, input [7:0] d, output logic [7:0] q); assign pad = oe ? d : 'z; always_ff @(posedge clk) q <= pad; endmodule

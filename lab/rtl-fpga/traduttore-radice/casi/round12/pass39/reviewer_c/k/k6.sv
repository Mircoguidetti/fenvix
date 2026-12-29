// power/ground pins and inout pads
module k6(input clk, inout vdd, inout [7:0] pad, input oe, input [7:0] d, output logic [7:0] q); assign pad=oe?d:8'hzz; always_ff @(posedge clk) q<=pad; endmodule

`unconnected_drive pull1
module ud_s(input en, input [3:0] d, output [3:0] q); assign q = en ? d : 4'd0; endmodule
`nounconnected_drive
module udc(input clk, input [3:0] d, output [3:0] q, r); ud_s a(.d(d), .q(q)); ud_s b(.en(), .d(d), .q(r)); endmodule

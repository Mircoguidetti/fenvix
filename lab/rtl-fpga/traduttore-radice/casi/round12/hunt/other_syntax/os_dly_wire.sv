module os_dly_wire(input clk, input [7:0] a, output logic [7:0] q); wire #1 ck = clk; always @(posedge ck) q <= a; endmodule

module tie(output logic [3:0] o); assign o=4'd6; endmodule
module p4(input clk, input [3:0] d, output logic [3:0] q); logic [3:0] e=0; tie u(.o(e)); always_latch if(e[0]) q=d; else if(clk) q=e; endmodule

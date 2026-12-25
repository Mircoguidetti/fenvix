module ra_latch_own_wire(input clk, input e, input [7:0] a, output logic [7:0] x, y); wire [7:0] w = x + 1; always_latch if (e) begin x = a; y = w; end endmodule

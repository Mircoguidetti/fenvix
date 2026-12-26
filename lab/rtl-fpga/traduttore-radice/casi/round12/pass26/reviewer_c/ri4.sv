module ri4(input clk, input [3:0] v, output logic o1); wire z = 0;  assign o1 = (8'd3 / 8'd0) != (z ? 4'd5 : v); endmodule

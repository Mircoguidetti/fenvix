module ri7(input clk, input [3:0] v, output logic o1); wire z = 0;  assign o1 = 8'hxx > (z ? 4'd5 : v); endmodule

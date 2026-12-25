module xe2(input clk, input [2:0] ra, rb, wa, input we, input [15:0] d, input [6:0] op, output logic [7:0] flags, output logic [31:0] r);
 logic [15:0] rf[8]; always_ff @(posedge clk) if (we) rf[wa] <= d;
 assign r = rf[ra] - rf[rb]; assign flags = {op, r[31]};
endmodule

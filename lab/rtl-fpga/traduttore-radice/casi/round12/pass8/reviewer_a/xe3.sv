module xe3(input clk, input [2:0] ra, rb, wa, input we, input [15:0] d, input [6:0] op, output logic [7:0] flags);
 logic [15:0] rf[8]; always_ff @(posedge clk) if (we) rf[wa] <= d;
 int diff; always_comb diff = rf[ra] - rf[rb]; assign flags = {op, diff[31]};
endmodule

module xe4(input clk, input [2:0] ra, rb, wa, input we, input [15:0] d, input [6:0] op, output logic [7:0] flags);
 logic [15:0] rf[8]; always_ff @(posedge clk) if (we) rf[wa] <= d;
 logic [31:0] diff; always_comb begin diff = 32'(rf[ra]); diff = diff - 32'(rf[rb]); flags = {op, diff[31]}; end
endmodule

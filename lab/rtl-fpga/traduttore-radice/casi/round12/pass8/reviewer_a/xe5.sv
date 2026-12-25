module xe5(input clk, input [2:0] ra, rb, wa, input we, input [15:0] d, input [6:0] op, output logic [7:0] flags);
 logic [15:0] rf[8]; always_ff @(posedge clk) if (we) rf[wa] <= d;
 always_ff @(posedge clk) begin automatic logic [31:0] diff = 32'(rf[ra]) - 32'(rf[rb]); flags <= {op, diff[31]}; end
endmodule

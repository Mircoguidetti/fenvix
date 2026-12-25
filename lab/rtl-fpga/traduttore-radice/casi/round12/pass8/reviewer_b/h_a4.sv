module t(input clk, input [1:0] i, input [4:0] k, input [7:0] d, output logic [31:0] m); // position that wraps: 5 bits
 logic [4:0] p; assign p = {i,3'd0} + 5'd28;
 always_comb begin m = '1; m[5'({i,3'd0} + 5'd28) +: 2] = d[1:0]; m[p+5'd2] = d[3]; end
endmodule

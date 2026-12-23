module b_real_sr2(input clk, input a, input rst, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, output logic [15:0] q);
localparam shortreal s = 16777217.0; always @(posedge clk) q <= d + int'(s);
endmodule

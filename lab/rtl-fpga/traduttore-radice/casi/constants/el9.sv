module el9(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
localparam real F = 100.0e6; localparam integer D = F / 9600; localparam W = $clog2(D + 1); reg [W-1:0] c; always @(posedge clk) begin c <= c == D ? 0 : c + 1; q <= c + d; end
endmodule

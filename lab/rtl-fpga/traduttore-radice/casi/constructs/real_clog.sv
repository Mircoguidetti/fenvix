module real_clog(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam N = $clog2(int'(33.6 / 2)); wire [N-1:0] w = d; always @(posedge clk) q <= {w, 1'b1};
endmodule


module swap_nonblocking(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [7:0] t, u; always @(posedge clk) begin if (rst) begin t <= 1; u <= 2; end else begin t <= u; u <= t + d; end q <= {t, u}; end
endmodule


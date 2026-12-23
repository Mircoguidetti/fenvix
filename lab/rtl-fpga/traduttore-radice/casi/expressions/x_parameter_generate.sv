module x_parameter_generate(input clk, input [7:0] s, output reg [7:0] q);
  localparam P = 8'b1xxx0000 >= 8'd3;
  generate if (P) begin : g always @(posedge clk) q <= s; end else begin : g always @(posedge clk) q <= ~s; end endgenerate
endmodule

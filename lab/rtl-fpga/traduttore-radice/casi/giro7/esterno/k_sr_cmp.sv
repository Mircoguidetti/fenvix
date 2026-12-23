module k_sr_cmp(input clk, input a, input rst, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, output logic [15:0] q);
localparam shortreal T = 0.1; generate if (T * 10.0 == 1.0) begin always @(posedge clk) q <= d; end else begin always @(posedge clk) q <= d + 100; end endgenerate
endmodule

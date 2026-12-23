module i_par_stream_g(input clk, input a, input rst, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, output logic [15:0] q);
localparam logic [15:0] N = {<<{8'h01}}; generate if (N > 255) begin always @(posedge clk) q <= d; end else begin always @(posedge clk) q <= d + 100; end endgenerate
endmodule

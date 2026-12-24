module uc17(input clk, input a, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
generate case (-1) 4'hf: always @(posedge clk) q <= d; 32'hffffffff: always @(posedge clk) q <= ~d; default: always @(posedge clk) q <= 3; endcase endgenerate
endmodule

module uc16(input clk, input a, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
generate case (4'd15 + 4'd1) 5'd16: always @(posedge clk) q <= d; default: always @(posedge clk) q <= ~d; endcase endgenerate
endmodule

module c04_case_wide_items(input clk, input [2:0] a, input signed [2:0] s, output reg [2:0] q, output reg [2:0] r);
always @(posedge clk) begin case (a + 1) 4'd8: q <= 1; 3'd1: q <= 2; 32'd3: q <= 3; default: q <= 4; endcase
case (s) -1: r <= 1; -3'sd2: r <= 2; 3: r <= 3; 3'd4: r <= 4; default: r <= 0; endcase end
endmodule

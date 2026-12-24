module c09_packed_arr_signed_elem(input clk, input [7:0] a, output reg [7:0] q, output reg [7:0] r); typedef logic signed [3:0] s4; s4 [1:0] v; logic signed [1:0][3:0] w; assign v = a; assign w = a; always @(posedge clk) begin q <= v[1]; r <= w[1]; end
endmodule


module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
integer i; reg [7:0] x; always @(posedge clk) begin for (i = 0; i < 5; i = i + 1) x[i] <= a[i]; x[i] <= b[i]; x[i+1] <= 0; x[7] <= i[2]; end assign o = x; reg [7:0] y; always @(posedge clk) y <= {1'b1, 1'b0, b[5], a[4:0]}; assign e = y;
endmodule


module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic [7:0] y; always_ff @(posedge clk) begin y <= a; if (b[0]) begin y[3:0] <= 0; y[7] <= ~y[7]; end end logic [7:0] z; always_ff @(posedge clk) z <= b[0] ? {~z[7], a[6:4], 4'b0} : a; assign o = y; assign e = z;
endmodule

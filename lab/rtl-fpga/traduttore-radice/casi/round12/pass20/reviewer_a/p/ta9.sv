
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
task tk(input x, input [7:0] v, output [7:0] r); if (x) r = v; endtask reg [7:0] h, k; always @(posedge clk) begin tk(c, a, h); tk(1'b1, b, k); end reg [7:0] z, l; always @(posedge clk) begin if (c) z <= a; else z <= l; l <= b; end assign o = {h,k}; assign e = {z, l};
endmodule
